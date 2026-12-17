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
            steps { sh 'docker build -t $APP_NAME .' }
        }
        stage('Deploy') {
    steps {
        sh '''
            # First-time firewall setup: allow SSH, enable ufw 
            sudo ufw allow OpenSSH
            sudo ufw --force enable

            docker rm -f $APP_NAME || true

            if [ "$DEPLOY_MODE" = "private" ]; then
                # internal only - bind to localhost
                docker run -d --name $APP_NAME -p 127.0.0.1:8081:3000 --restart unless-stopped $APP_NAME
                # block external access on 80
                sudo ufw deny 80/tcp
            else
                # public - bind on all interfaces
                docker run -d --name $APP_NAME -p 80:3000 --restart unless-stopped $APP_NAME
                # open the port
                sudo ufw allow 80/tcp
            fi

            # show the current rules in the console 
            sudo ufw status
        '''
    }
}

    }
}
