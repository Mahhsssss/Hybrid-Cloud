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
            docker rm -f $APP_NAME || true

            if [ "$DEPLOY_MODE" = "private" ]; then
                # Deploy code and run container on the remote private VM
                scp -r public server Dockerfile ubuntu@100.77.57.16:~/app
                ssh -o StrictHostKeyChecking=no ubuntu@100.77.57.16 "
                    cd ~/app
                    docker rm -f $APP_NAME || true
                    docker build -t $APP_NAME .
                    docker run -d --name $APP_NAME -p 8081:3000 --restart unless-stopped $APP_NAME
                "
            else
                # public deploy (stays on EC2)
                docker run -d --name $APP_NAME -p 80:3000 --restart unless-stopped $APP_NAME
                bash ./apply-ufw.sh public
            fi


            # apply editable rules from security-rules.yaml
            bash ./apply-ufw.sh "$DEPLOY_MODE"
        '''
    }
}


    }
}
