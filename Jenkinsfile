pipeline {
    agent any

    environment {
        DOCKERHUB_USER = 'priyanshu907'
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'feature/github-actions',
                    url: 'https://github.com/priyanshuranjan90777-prog/microservice-docker-app.git'
            }
        }

        stage('Verify Repository') {
            steps {
                sh 'pwd'
                sh 'ls -a'
            }
        }

        stage('Run Tests') {
            steps {
                dir('vote') {
                    sh '''
                        python3 -m venv venv
                        . venv/bin/activate
                        pip install -r requirements.txt

                        echo "Checking Python syntax..."
                        python -m py_compile app.py

                        echo "Application syntax is valid."
                    '''
                }
            }
        }

        stage('Build Vote Image') {
            steps {
                sh 'docker build -t vote-app:v1 ./vote'
            }
        }

        stage('Build Result Image') {
            steps {
                sh 'docker build -t result-app:v1 ./result'
            }
        }

        stage('Build Worker Image') {
            steps {
                sh 'docker build -t worker-app:v1 ./worker'
            }
        }

        stage('Verify Images') {
            steps {
                sh 'docker images'
            }
        }

        stage('Docker Login') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'jenkins-creds',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh '''
                        echo $DOCKER_PASS | docker login -u $DOCKER_USER --password-stdin
                    '''
                }
            }
        }

        stage('Tag Images') {
            steps {
                sh '''
                    docker tag vote-app:v1 $DOCKERHUB_USER/vote-app:v1
                    docker tag result-app:v1 $DOCKERHUB_USER/result-app:v1
                    docker tag worker-app:v1 $DOCKERHUB_USER/worker-app:v1
                '''
            }
        }

        stage('Push Images') {
            steps {
                sh '''
                    docker push $DOCKERHUB_USER/vote-app:v1
                    docker push $DOCKERHUB_USER/result-app:v1
                    docker push $DOCKERHUB_USER/worker-app:v1
                '''
            }
        }

        stage('Deploy to EC2') {
            steps {
                sh '''
                    cd $WORKSPACE

                    docker compose -f docker-compose.yml down || true
                    docker compose -f docker-compose.yml pull
                    docker compose -f docker-compose.yml up -d
                '''
            }
        }

        stage('Verify Deployment') {
            steps {
                sh 'docker ps'
            }
        }
    }

    post {

        success {
            echo 'Pipeline completed successfully!'
            echo 'Application deployed successfully on EC2.'
        }

        failure {
            echo 'Pipeline Failed!'
        }

        always {
            sh 'docker logout || true'
            echo 'Pipeline Execution Completed'
        }
    }
}
