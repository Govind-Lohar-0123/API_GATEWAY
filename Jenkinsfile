pipeline {
    agent any

    options {
        timestamps()
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Jenkins has checked out the repository configured in this Pipeline job.'
            }
        }

        stage('Build Docker image and run tests') {
            steps {
                echo 'Docker builds the Maven stage. The Dockerfile runs mvn clean package, including tests.'
                bat 'docker compose build app'
            }
        }

        stage('Deploy container') {
            steps {
                echo 'Start or replace the application container.'
                bat 'docker compose up -d --remove-orphans'
            }
        }

        stage('Verify deployment') {
            steps {
                echo 'Wait briefly, then call the application endpoint.'
                bat '''
                    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; Start-Sleep -Seconds 5; $response=Invoke-RestMethod -Uri 'http://localhost:8081/api/hello' -TimeoutSec 15; $response | ConvertTo-Json -Depth 5; if ($response.status -ne 'UP') { throw 'Application health check failed' }"
                '''
            }
        }
    }

    post {
        success {
            echo 'Deployment succeeded. Open http://localhost:8081/api/hello'
        }
        failure {
            echo 'Pipeline failed. Open Console Output and check the first failing stage.'
        }
    }
}
