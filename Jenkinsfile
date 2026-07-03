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

    }
}