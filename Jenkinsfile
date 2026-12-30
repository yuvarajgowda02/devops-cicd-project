pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

    environment {
        AWS_REGION = 'eu-north-1'
        ECR_REGISTRY = '846328243084.dkr.ecr.eu-north-1.amazonaws.com'
        ECR_REPO = "${ECR_REGISTRY}/devops-app"
        APP_HOST = '10.0.1.38'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                script {
                    def commitHash = sh(
                        script: 'git rev-parse HEAD',
                        returnStdout: true
                    ).trim()

                    def shortCommit = commitHash.take(7)

                    env.IMAGE_TAG = "${env.BUILD_NUMBER}-${shortCommit}"

                    echo "Docker Image Tag: ${env.IMAGE_TAG}"
                }
            }
        }

        stage('Build and Test') {
            steps {
                sh '''
                    python3 -m venv .venv
                    . .venv/bin/activate

                    pip install -r requirements-dev.txt

                    python -m pytest tests/ -v \
                        --junitxml=results.xml
                '''
            }

            post {
                always {
                    junit allowEmptyResults: true,
                          testResults: 'results.xml'
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t "$ECR_REPO:$IMAGE_TAG" .
                '''
            }
        }

        stage('Push to Amazon ECR') {
            steps {
                sh '''
                    aws ecr get-login-password \
                        --region "$AWS_REGION" | \
                    docker login \
                        --username AWS \
                        --password-stdin "$ECR_REGISTRY"

                    docker push "$ECR_REPO:$IMAGE_TAG"
                '''
            }
        }

        stage('Deploy to EC2') {
            steps {
                sshagent(credentials: ['ec2-ssh-key']) {
                    sh '''
                        scp scripts/deploy.sh \
                            ubuntu@"$APP_HOST":/tmp/deploy.sh

                        ssh ubuntu@"$APP_HOST" \
                            "bash /tmp/deploy.sh '$ECR_REPO:$IMAGE_TAG' '$AWS_REGION'"
                    '''
                }
            }
        }

        stage('Verify Deployment') {
            steps {
                sh '''
                    curl --fail --retry 5 \
                        --retry-delay 3 \
                        "http://$APP_HOST/health"
                '''
            }
        }
    }

    post {
        success {
            echo 'Deployment completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Jenkins console logs.'
        }

        always {
            sh 'docker logout "$ECR_REGISTRY" || true'
        }
    }
}