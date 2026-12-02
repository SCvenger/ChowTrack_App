"""
resultados_a_serenity.py — Convierte los resultados de pytest y flutter test al
formato JSON de Serenity BDD, para que `mvn verify` (serenity-maven-plugin)
genere el reporte HTML de Serenity.

Serenity no ejecuta pruebas de Python ni de Dart. Este script NO inventa
resultados: lee los archivos que generan las pruebas reales y traduce cada
caso (nombre, archivo, duración, resultado y error) a un "test outcome".

Escenarios Gherkin (qa/features/**/*.feature):
  Cada escenario documenta una prueba existente y se enlaza con ella mediante
  una etiqueta:
    @pytest:<nombre de la función>          → backend
    @flutter:<nombre de la prueba en slug>  → frontend (sin tildes, minúsculas, guiones)
  Si la prueba tiene su escenario, Serenity muestra sus pasos Dado/Cuando/Entonces.
  El resultado de los pasos es SIEMPRE el de la prueba real; si falla, el error
  se adjunta al último paso. En un "Esquema del escenario", la fila n de
  Ejemplos corresponde a la ejecución n de la prueba parametrizada.

Entradas (por defecto, relativas a la raíz del proyecto):
  .ci-reports/backend/resultados.xml    → JUnit XML de pytest
  .ci-reports/frontend/resultados.json  → reporte JSON de flutter test
  .ci-reports/frontend/capturas/*.png   → fotogramas opcionales de Flutter
  qa/features/                          → escenarios Gherkin

Salida (por defecto):
  qa/serenity/target/site/serenity/*.json

Uso:
  python qa/serenity/resultados_a_serenity.py [--raiz RUTA] [--salida RUTA]

Solo usa la librería estándar de Python.
"""

import argparse
import hashlib
import json
import re
import shutil
import sys
import unicodedata
import xml.etree.ElementTree as ET  # el XML lo genera pytest en el mismo pipeline
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from pathlib import Path

ZONA = timezone(timedelta(hours=-4))  # Bolivia, sin horario de verano
ZONA_ID = "America/La_Paz"

# Nombre de cada archivo de pruebas cuando no tiene .feature (respaldo).
FEATURES = {
    "test_1_logica_pura": "Backend - Lógica pura (distancia, regla de 1 hora, SIFT)",
    "test_2_validacion_datos": "Backend - Validación de datos de entrada",
    "test_3_con_mocks": "Backend - Endpoints con Supabase simulado",
    "test_4_salud": "Backend - Módulo Salud (carnet veterinario)",
    "test_login": "Backend - Inicio de sesión (esquema)",
    "test_registro_mascota": "Backend - Registro de mascota",
    "health_module_test": "Frontend - Módulo Salud",
    "ux_fixes_test": "Frontend - Validaciones y accesibilidad",
    "pet_detail_view_test": "Frontend - Detalle de mascota",
    "widget_test": "Frontend - Pantalla de acceso",
}

PALABRAS_PASO = ("Dado", "Dada", "Dados", "Dadas", "Cuando", "Entonces", "Y", "E", "Pero")


def fecha_serenity(dt: datetime) -> str:
    """Formato ZonedDateTime de Java: 2026-11-18T17:06:10.123-04:00[America/La_Paz]"""
    return dt.astimezone(ZONA).isoformat(timespec="milliseconds") + f"[{ZONA_ID}]"


def slug(texto: str) -> str:
    """'HealthFormat días restantes' → 'healthformat-dias-restantes'"""
    sin_tildes = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", sin_tildes.lower()).strip("-")


# ── Lectura de los .feature ─────────────────────────────────────────────────

def leer_features(carpeta: Path):
    """Devuelve {clave: escenario}. clave = 'pytest:func' o 'flutter:slug'."""
    escenarios, duplicadas = {}, []
    for ruta in sorted(carpeta.rglob("*.feature")):
        feature, fondo, actual, etiquetas = None, [], None, []
        destino = None  # lista donde se agregan los pasos: fondo o escenario
        for linea in ruta.read_text(encoding="utf-8").splitlines():
            texto = linea.strip()
            if not texto or texto.startswith("#"):
                continue
            if texto.startswith("@"):
                etiquetas += texto.split()
                continue
            clave_kw, _, resto = texto.partition(":")
            kw = clave_kw.strip()
            if kw == "Característica":
                feature = resto.strip()
            elif kw == "Antecedentes":
                destino = fondo
            elif kw in ("Escenario", "Esquema del escenario"):
                claves = [e[1:] for e in etiquetas
                          if e.startswith(("@pytest:", "@flutter:"))]
                actual = {"titulo": resto.strip(), "feature": feature,
                          "archivo": ruta.relative_to(carpeta).as_posix(),
                          "fondo": fondo, "pasos": [], "cabecera": None, "filas": []}
                for clave in claves:
                    if clave in escenarios:
                        duplicadas.append(clave)
                    escenarios[clave] = actual
                etiquetas, destino = [], actual["pasos"]
            elif kw == "Ejemplos":
                destino = None
            elif texto.startswith("|") and actual is not None:
                celdas = [c.strip() for c in texto.strip("|").split("|")]
                if actual["cabecera"] is None:
                    actual["cabecera"] = celdas
                else:
                    actual["filas"].append(celdas)
            elif texto.split(" ", 1)[0] in PALABRAS_PASO and destino is not None:
                destino.append(texto)
    return escenarios, duplicadas


def pasos_de(escenario, indice):
    """Pasos del escenario; en un esquema, reemplaza <columna> con la fila `indice`."""
    valores = {}
    if escenario["filas"]:
        if indice < len(escenario["filas"]):
            valores = dict(zip(escenario["cabecera"], escenario["filas"][indice]))
        else:
            print(f"[AVISO] '{escenario['titulo']}' tiene menos filas de Ejemplos "
                  f"que ejecuciones; la ejecución {indice + 1} se muestra sin valores.")

    def sustituir(t):
        return re.sub(r"<([^<>]+)>", lambda m: valores.get(m.group(1), m.group(0)), t)

    titulo = escenario["titulo"]
    if valores:
        titulo += " [" + ", ".join(valores.values()) + "]"
    return (titulo,
            [(sustituir(p), True) for p in escenario["fondo"]] +
            [(sustituir(p), False) for p in escenario["pasos"]])


# ── Construcción del "test outcome" de Serenity ────────────────────────────

def outcome(*, capa, archivo, nombre, resultado, duracion_ms, inicio,
            error=None, escenario=None, indice=0):
    herramienta = "pytest" if capa == "Backend" else "flutter test"
    origen = f"{archivo} :: {nombre}"
    fin = inicio + timedelta(milliseconds=duracion_ms)

    if escenario:
        feature = escenario["feature"] or FEATURES.get(archivo, archivo)
        titulo, lista = pasos_de(escenario, indice)
        descripcion = (f"Escenario documentado en qa/features/{escenario['archivo']}. "
                       f"Resultado de la prueba real {origen} ({herramienta}).")
    else:
        feature = FEATURES.get(archivo, f"{capa} - {archivo}")
        titulo = nombre.replace("_", " ").strip()
        if titulo.lower().startswith("test "):
            titulo = titulo[5:]
        titulo = titulo[:1].upper() + titulo[1:]
        lista = [(f"Ejecutar {origen}", False)]
        descripcion = f"Resultado de la prueba real {origen} ({herramienta})."

    reparto = max(1, len(lista))
    pasos = []
    for i, (texto, es_fondo) in enumerate(lista, start=1):
        pasos.append({
            "number": i,
            "description": texto,
            "duration": duracion_ms // reparto,
            "startTime": fecha_serenity(inicio),
            "screenshots": [],
            "result": resultado,
            "precondition": es_fondo,
            "level": 0,
        })

    story_id = slug(feature)
    datos = {
        "name": titulo,
        # El nombre original es único por ejecución; el slug no (p. ej. -90.1 y 90.1).
        "id": f"{story_id};{nombre}",
        "scenarioId": f"{story_id}:{nombre}",
        "methodName": nombre,
        "testSteps": pasos,
        "userStory": {
            "id": story_id,
            "storyName": feature,
            "displayName": feature,
            "path": capa.lower(),
            "pathElements": [{"name": capa.lower(), "description": capa}],
            "type": "feature",
        },
        "title": titulo,
        "description": descripcion,
        "tags": [
            {"name": capa, "type": "capa", "displayName": capa},
            {"name": feature, "type": "feature", "displayName": feature},
            {"name": herramienta, "type": "herramienta", "displayName": herramienta},
        ],
        "startTime": fecha_serenity(inicio),
        "endTime": fecha_serenity(fin),
        "duration": duracion_ms,
        "projectKey": "",
        "manual": False,
        "testSource": "JUnit",
        "result": resultado,
    }
    if error:
        tipo, mensaje = error
        falla = {"errorType": tipo, "message": mensaje[:4000], "stackTrace": []}
        pasos[-1]["exception"] = falla
        datos["testFailureCause"] = falla
        datos["testFailureClassname"] = tipo
        datos["testFailureMessage"] = mensaje[:4000]
    return datos


# ── Lectura de resultados ───────────────────────────────────────────────────

def desde_pytest(xml_path: Path):
    """Produce (clave, kwargs de outcome) por cada caso ejecutado."""
    raiz = ET.parse(xml_path).getroot()
    suites = [raiz] if raiz.tag == "testsuite" else raiz.findall("testsuite")
    for suite in suites:
        ts = suite.get("timestamp")
        inicio = datetime.fromisoformat(ts) if ts else datetime.now(ZONA)
        if inicio.tzinfo is None:
            inicio = inicio.astimezone()
        for caso in suite.findall("testcase"):
            archivo = (caso.get("classname") or "").split(".")[-1]
            nombre = caso.get("name")
            dur = int(float(caso.get("time") or 0) * 1000)
            resultado, error = "SUCCESS", None
            for etiqueta, res in (("failure", "FAILURE"), ("error", "ERROR")):
                nodo = caso.find(etiqueta)
                if nodo is not None:
                    resultado = res
                    error = (nodo.get("type") or etiqueta,
                             (nodo.get("message") or "") + "\n" + (nodo.text or ""))
            if caso.find("skipped") is not None:
                resultado = "SKIPPED"
            yield ("pytest:" + nombre.split("[")[0],
                   dict(capa="Backend", archivo=archivo, nombre=nombre,
                        resultado=resultado, duracion_ms=dur, inicio=inicio, error=error))
            inicio += timedelta(milliseconds=dur)


def desde_flutter(json_path: Path):
    """Produce (clave, kwargs de outcome) por cada prueba visible de flutter."""
    suites, pruebas, errores = {}, {}, {}
    eventos = [json.loads(l) for l in json_path.read_text(encoding="utf-8").splitlines()
               if l.strip().startswith("{")]
    if not eventos or eventos[-1].get("type") != "done":
        raise ValueError("el reporte Flutter terminó sin el evento final 'done'")
    # Los tiempos de flutter son milisegundos desde el inicio; el archivo se
    # termina de escribir al final, así que su fecha marca el último evento.
    fin = datetime.fromtimestamp(json_path.stat().st_mtime, ZONA)
    inicio_base = fin - timedelta(milliseconds=max((e.get("time", 0) for e in eventos), default=0))
    for ev in eventos:
        tipo = ev.get("type")
        if tipo == "suite":
            suites[ev["suite"]["id"]] = ev["suite"]["path"]
        elif tipo == "testStart":
            pruebas[ev["test"]["id"]] = ev["test"] | {"inicio": ev.get("time", 0)}
        elif tipo == "error":
            errores.setdefault(ev["testID"], []).append(ev.get("error", ""))
        elif tipo == "testDone" and not ev.get("hidden"):
            t = pruebas[ev["testID"]]
            archivo = Path(suites.get(t["suiteID"], "desconocido")).stem
            res = {"success": "SUCCESS", "failure": "FAILURE",
                   "error": "ERROR"}.get(ev.get("result"), "ERROR")
            if ev.get("skipped"):
                res = "SKIPPED"
            errs = errores.get(ev["testID"])
            yield ("flutter:" + slug(t["name"]),
                   dict(capa="Frontend", archivo=archivo, nombre=t["name"], resultado=res,
                        duracion_ms=max(0, ev.get("time", 0) - t["inicio"]),
                        inicio=inicio_base + timedelta(milliseconds=t["inicio"]),
                        error=("TestFailure", "\n".join(errs)) if errs else None))


def preparar_salida(salida: Path) -> Path:
    """
    Vacía la carpeta de salida sin borrarla. En Windows, borrar la carpeta
    completa falla si está abierta en el Explorador o en una terminal, y eso
    dejaba el reporte vacío.
    """
    salida.mkdir(parents=True, exist_ok=True)
    bloqueados = []
    for item in salida.iterdir():
        try:
            if item.is_dir():
                shutil.rmtree(item)
            else:
                item.unlink()
        except OSError:
            bloqueados.append(item.name)
    viejos = [n for n in bloqueados if n.endswith(".json")]
    if viejos:
        print(f"[ERROR] No se pudieron borrar {len(viejos)} resultados anteriores en {salida}.")
        print("        Cierra los programas que tengan abierta esa carpeta y vuelve a ejecutar.")
        sys.exit(1)
    if bloqueados:
        print(f"[AVISO] {len(bloqueados)} archivos del reporte anterior están en uso; "
              "Serenity los reemplazará.")
    return salida


def main():
    aqui = Path(__file__).resolve().parent
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    ap.add_argument("--raiz", type=Path, default=aqui.parents[1],
                    help="Raíz del proyecto ChowTrack (por defecto, dos niveles arriba)")
    ap.add_argument("--salida", type=Path, default=aqui / "target" / "site" / "serenity",
                    help="Carpeta donde se escriben los JSON de Serenity")
    ap.add_argument("--exigir-resultados", action="store_true",
                    help="Falla si falta el reporte de backend o frontend")
    args = ap.parse_args()

    backend = args.raiz / ".ci-reports" / "backend" / "resultados.xml"
    frontend = args.raiz / ".ci-reports" / "frontend" / "resultados.json"
    escenarios, duplicadas = leer_features(args.raiz / "qa" / "features")
    for clave in duplicadas:
        print(f"[AVISO] La etiqueta @{clave} aparece en más de un escenario.")
    print(f"Escenarios Gherkin leídos: {len(escenarios)}")

    resultados = {}
    for nombre, ruta, lector in (("backend", backend, desde_pytest),
                                 ("frontend", frontend, desde_flutter)):
        if not ruta.is_file() and not args.exigir_resultados:
            print(f"[AVISO] No existe {ruta}; se omite {nombre}.")
            continue
        try:
            casos = list(lector(ruta))
            if not casos:
                raise ValueError("no contiene casos ejecutados")
        except (OSError, ValueError, ET.ParseError) as error:
            ap.exit(1, f"[ERROR] No se pudo leer el reporte de {nombre}: {error}\n")
        resultados[nombre] = casos
    if not resultados:
        ap.exit(1, "[ERROR] No se encontró ningún resultado de pruebas.\n")

    salida = preparar_salida(args.salida)

    totales, usadas, sin_escenario = {}, set(), []
    ejecuciones = defaultdict(int)
    capturas = 0
    for nombre, casos in resultados.items():
        for clave, kwargs in casos:
            escenario = escenarios.get(clave)
            if escenario:
                usadas.add(clave)
            else:
                sin_escenario.append(f"{kwargs['archivo']} :: {kwargs['nombre']}")
            datos = outcome(**kwargs, escenario=escenario, indice=ejecuciones[clave])
            ejecuciones[clave] += 1
            h = hashlib.sha256(datos["id"].encode()).hexdigest()
            if nombre == "frontend" and datos["testSteps"]:
                img = frontend.parent / "capturas" / f"{clave.removeprefix('flutter:')}.png"
                if img.is_file():
                    destino = salida / f"flutter-{h}.png"
                    shutil.copyfile(img, destino)
                    datos["testSteps"][-1]["screenshots"].append({
                        # Serenity reads the dimensions from this path and links the basename in the HTML.
                        "screenshot": str(destino.resolve()),
                        "screenshotName": destino.name,
                        "timeStamp": int(img.stat().st_mtime * 1000),
                    })
                    capturas += 1
            (salida / f"{h}.json").write_text(
                json.dumps(datos, ensure_ascii=False), encoding="utf-8")
            totales[datos["result"]] = totales.get(datos["result"], 0) + 1
        print(f"{nombre}: {len(casos)} pruebas convertidas")
    print(f"Capturas Flutter adjuntas: {capturas}")

    for clave, esc in escenarios.items():
        if esc["filas"] and clave in usadas and ejecuciones[clave] != len(esc["filas"]):
            print(f"[AVISO] @{clave}: {len(esc['filas'])} filas de Ejemplos para "
                  f"{ejecuciones[clave]} ejecuciones.")
    sin_prueba = sorted(set(escenarios) - usadas)
    print(f"Pruebas enlazadas a un escenario Gherkin: "
          f"{sum(totales.values()) - len(sin_escenario)} de {sum(totales.values())}")
    for t in sin_escenario:
        print(f"[AVISO] Prueba sin escenario Gherkin: {t}")
    for clave in sin_prueba:
        print(f"[AVISO] Escenario sin prueba ejecutada: @{clave}")
    print("Resultados:", ", ".join(f"{k}={v}" for k, v in sorted(totales.items())))
    print(f"JSON de Serenity en: {salida}")


if __name__ == "__main__":
    main()
