pipeline {
    agent any

    tools {
        // Mismas herramientas configuradas para el proyecto Taller QA.
        jdk 'JDK 25'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        PYTHON_EXE = 'C:\\Python313\\python.exe'
        CI = 'true'
    }

    stages {
        stage('Preparar reportes') {
            steps {
                dir('.ci-reports') {
                    deleteDir()
                }
                dir('qa/serenity/target/site/serenity') {
                    deleteDir()
                }
                bat 'if not exist .ci-reports\\backend mkdir .ci-reports\\backend'
                bat 'if not exist .ci-reports\\frontend mkdir .ci-reports\\frontend'
                script {
                    env.CHOWTRACK_REPORTS_READY = 'true'
                }
            }
        }

        stage('Preparar entorno Python') {
            steps {
                bat '"%PYTHON_EXE%" -m venv .ci-venv'
                bat '".ci-venv\\Scripts\\python.exe" -m pip install -r backend\\UniTest\\requirements-test.txt'
            }
        }

        stage('Pruebas backend') {
            steps {
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE', catchInterruptions: false) {
                    dir('backend/UniTest') {
                        bat '"%WORKSPACE%\\.ci-venv\\Scripts\\python.exe" -m pytest -p no:cacheprovider --junitxml="%WORKSPACE%\\.ci-reports\\backend\\resultados.xml" --html="%WORKSPACE%\\.ci-reports\\backend\\index.html" --self-contained-html --cov --cov-config=.coveragerc --cov-report="html:%WORKSPACE%\\.ci-reports\\backend\\cobertura"'
                    }
                }
            }
        }

        stage('Pruebas frontend') {
            steps {
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE', catchInterruptions: false) {
                    dir('frontend') {
                        powershell '''
                            $ErrorActionPreference = 'Stop'
                            $flutter = $env:CHOWTRACK_FLUTTER_CMD
                            if (!$flutter) { $flutter = 'C:\\src\\flutter\\bin\\flutter.bat' }
                            if (!(Test-Path -LiteralPath $flutter -PathType Leaf)) {
                                throw "Flutter no existe en '$flutter'. Configura CHOWTRACK_FLUTTER_CMD en el agente Jenkins."
                            }
                            $sdk = (Get-Item -LiteralPath $flutter).Directory.Parent.FullName
                            $env:GIT_CONFIG_COUNT = '1'
                            $env:GIT_CONFIG_KEY_0 = 'safe.directory'
                            $env:GIT_CONFIG_VALUE_0 = $sdk.Replace('\\', '/')
                            $report = Join-Path $env:WORKSPACE '.ci-reports/frontend'
                            $env:CHOWTRACK_SCREENSHOTS = Join-Path $report 'capturas'
                            & $flutter pub get
                            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
                            & $flutter test --no-pub --file-reporter "json:$report/resultados.json"
                            exit $LASTEXITCODE
                        '''
                    }
                }
            }
        }

        stage('Reporte Serenity') {
            steps {
                // Convierte los resultados reales de pytest y flutter al formato
                // de Serenity y genera el reporte con serenity-maven-plugin.
                bat '".ci-venv\\Scripts\\python.exe" qa\\serenity\\resultados_a_serenity.py --exigir-resultados'
                script {
                    def mavenCmd = tool(name: 'Maven 3.10.0', type: 'maven') + '\\bin\\mvn.cmd'
                    withEnv(['CHOWTRACK_MAVEN=' + mavenCmd]) {
                        powershell '''
                            $ErrorActionPreference = 'Stop'
                            if (!(Test-Path -LiteralPath $env:CHOWTRACK_MAVEN -PathType Leaf)) {
                                throw "Maven no existe en '$env:CHOWTRACK_MAVEN'. Corrige la ruta en Administrar Jenkins > Herramientas."
                            }
                            & $env:CHOWTRACK_MAVEN -B -itr -f qa/serenity/pom.xml verify
                            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
                            $site = 'qa/serenity/target/site/serenity'
                            if (!(Test-Path "$site/index.html" -PathType Leaf)) {
                                throw 'Maven terminó sin generar el index.html de Serenity.'
                            }
                            & .\\.ci-venv\\Scripts\\python.exe -m zipfile -c '.ci-reports/serenity.zip' $site
                            exit $LASTEXITCODE
                        '''
                    }
                }
            }
        }
    }

    post {
        always {
            script {
                if (!env.WORKSPACE || env.CHOWTRACK_REPORTS_READY != 'true') {
                    echo 'La ejecución terminó antes de preparar los reportes. Se omite la publicación.'
                    return
                }
                archiveArtifacts artifacts: '.ci-reports/**', allowEmptyArchive: true
                if (fileExists('.ci-reports/backend/resultados.xml')) {
                    junit testResults: '.ci-reports/backend/resultados.xml'
                }
                if (fileExists('.ci-reports/serenity.zip')) {
                    publishHTML(target: [
                        reportDir: 'qa/serenity/target/site/serenity',
                        reportFiles: 'index.html',
                        reportName: 'Serenity Report',
                        keepAll: true,
                        alwaysLinkToLastBuild: true,
                        allowMissing: false
                    ])
                }
                if (fileExists('.ci-reports/backend/index.html')) {
                    publishHTML(target: [
                        reportDir: '.ci-reports/backend',
                        reportFiles: 'index.html',
                        reportName: 'Pruebas backend',
                        keepAll: true,
                        alwaysLinkToLastBuild: false,
                        allowMissing: false
                    ])
                }
                if (fileExists('.ci-reports/backend/cobertura/index.html')) {
                    publishHTML(target: [
                        reportDir: '.ci-reports/backend/cobertura',
                        reportFiles: 'index.html',
                        reportName: 'Cobertura backend',
                        keepAll: true,
                        alwaysLinkToLastBuild: false,
                        allowMissing: false
                    ])
                }
            }
        }
    }
}
