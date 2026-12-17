pipeline {
    agent any
    parameters {
        choice(name: 'DEPLOY_MODE',
               choices: ['public', 'private'],
               description: 'public = reachable on the internet, private = internal only')
    }
    environment {
        APP_NAME = 'myapp'
    }
    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Build image') {
            steps { sh 'docker build -t $APP_NAME ./server' }
        }
        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f $APP_NAME || true
                    if [ "$DEPLOY_MODE" = "private" ]; then
                        # internal only - bind to localhost
                        docker run -d --name $APP_NAME -p 127.0.0.1:8081:80 --restart unless-stopped $APP_NAME
                        # close the port in the firewall
                        sudo ufw delete allow 8081 2>/dev/null || true
                    else
                        # public - bind on all interfaces
                        docker run -d --name $APP_NAME -p 80:80 --restart unless-stopped $APP_NAME
                        # open the port
                        sudo ufw allow 80/tcp
                    fi
                '''
            }
        }
    }
}

