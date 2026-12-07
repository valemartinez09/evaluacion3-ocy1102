pipeline {
    agent any

    environment {
        APP_NAME = "securedev-flask"
        NETWORK = "devsecops-net"
    }

    stages {
        stage('1. Construcción (Build)') {
            steps {
                echo 'Construyendo imagen Docker de la aplicación Flask...'
                sh 'docker build -t ${APP_NAME}:latest .'
            }
        }

        stage('2. Pruebas y Despliegue Staging') {
            steps {
                echo 'Levantando entorno de pruebas (Staging)...'
                sh '''
                    docker rm -f ${APP_NAME}-staging || true
                    docker run -d --name ${APP_NAME}-staging --network ${NETWORK} -p 5001:5000 ${APP_NAME}:latest
                    sleep 5
                    curl -f http://${APP_NAME}-staging:5000/
                '''
            }
        }

        stage('3. Pruebas Automatizadas de Seguridad (OWASP ZAP)') {
            steps {
                echo 'Ejecutando escaneo DAST con OWASP ZAP sobre ruta vulnerable...'
                sh '''
                    mkdir -p zap-reports
                    chmod 777 zap-reports
                    docker run --rm --network ${NETWORK} \
                      -v "$WORKSPACE/zap-reports:/zap/wrk/:rw" \
                      -u root \
                      ghcr.io/zaproxy/zaproxy:stable \
                      zap-baseline.py -t "http://${APP_NAME}-staging:5000/?input=test" \
                      -r zap_report.html || true
                '''
            }
            post {
                always {
                    publishHTML(target: [
                        allowMissing: true,
                        alwaysLinkToLastBuild: true,
                        keepAll: true,
                        reportDir: 'zap-reports',
                        reportFiles: 'zap_report.html',
                        reportName: 'Reporte OWASP ZAP'
                    ])
                }
            }
        }

        stage('4. Despliegue a Producción') {
            steps {
                echo 'Desplegando contenedor en Producción...'
                sh '''
                    docker rm -f ${APP_NAME}-staging || true
                    docker rm -f ${APP_NAME}-prod || true
                    docker run -d --name ${APP_NAME}-prod --network ${NETWORK} -p 5000:5000 ${APP_NAME}:latest
                '''
            }
        }
    }
}