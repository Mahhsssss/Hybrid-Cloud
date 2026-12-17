pipeline {
    agent any
    environment {
        APP_NAME = 'myapp'
        APP_PORT = '80'
    }
    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Build image') {
            steps {
                sh 'docker build -t $APP_NAME .'
            }
        }
        stage('Run container') {
            steps {
                sh '''
                    docker rm -f $APP_NAME || true
                    docker run -d --name $APP_NAME -p $APP_PORT:80 --restart unless-stopped $APP_NAME
                '''
            }
        }
    }
}

