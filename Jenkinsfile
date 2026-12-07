stage('3. Pruebas Automatizadas de Seguridad (OWASP ZAP)') {
    steps {
        echo 'Ejecutando escaneo DAST con OWASP ZAP sobre ruta vulnerable...'
        sh '''
            mkdir -p zap-reports
            chmod 777 zap-reports
            docker run --rm --network devsecops-net \
              -v "$WORKSPACE/zap-reports:/zap/wrk/:rw" \
              -u root \
              ghcr.io/zaproxy/zaproxy:stable \
              zap-baseline.py -t "http://securedev-flask-staging:5000/?input=test" \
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