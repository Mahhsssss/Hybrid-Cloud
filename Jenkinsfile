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
        stage('Approve public deploy') {
        when { expression { params.DEPLOY_MODE == 'public' } }
        steps {
        script {
            input message: 'Deploy PUBLIC? This opens port 80 to the internet.',
                  ok: 'Approve'
                }
            }    
        }
        stage('Deploy') {
    steps {
        sh '''
            if [ "$DEPLOY_MODE" = "private" ]; then
                # Create the app directory on the private VM
                ssh -i /var/lib/jenkins/.ssh/id_ed25519 \
                    -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=no \
                    vboxuser@100.77.57.16 \
                    "mkdir -p /home/vboxuser/app"

                # Copy the application files to the private VM
                scp -i /var/lib/jenkins/.ssh/id_ed25519 \
                    -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=no \
                    -r public server Dockerfile \
                    vboxuser@100.77.57.16:/home/vboxuser/app/

                # Build and run the app on the private VM only
                ssh -i /var/lib/jenkins/.ssh/id_ed25519 \
                    -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=no \
                    vboxuser@100.77.57.16 \
                    "set -e; cd /home/vboxuser/app; docker rm -f myapp 2>/dev/null || true; docker build -t myapp .; docker run -d --name myapp -p 127.0.0.1:8081:3000 --restart unless-stopped myapp"
            else
                # Public deploy stays on EC2
                docker rm -f "$APP_NAME" || true
                docker run -d --name "$APP_NAME" -p 80:3000 --restart unless-stopped "$APP_NAME"
                bash ./apply-ufw.sh public
            fi
        '''
    }
}



    }
}
