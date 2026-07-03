pipeline {
    agent any

    stages {

        stage('Check Docker') {
            steps {
                sh 'docker --version'
                sh 'docker ps'
            }
        }
        stage('Workspace Info') {
            steps {
                sh 'pwd'
                sh 'ls -la'
            }
        }
        stage('Check Files') {
            steps {
                sh 'test -f compose/docker-compose.yml'
                sh 'test -f jenkins/Dockerfile'
            }
        }
        stage('Validate Compose') {
            steps {
                sh 'docker compose -f compose/docker-compose.yml config'
            }
        }
        stage('Build Images') {
            steps {
                sh 'docker compose -f compose/docker-compose.yml build'
            }
        }
        stage('Run Containers') {
            steps {
                sh 'docker compose -f compose/docker-compose.yml up -d'
            }
        }
        stage('Health Check') {
            steps {
                sh 'docker exec compose_nginx wget -qO- http://localhost'
            }
        }
    }
}