pipeline {

agent {
    docker {
        image 'icemart-jenkins-agent:latest'
        args '-v /var/run/docker.sock:/var/run/docker.sock --group-add=999'
        reuseNode true
    }
}

    environment {
        DOCKER_IMAGE = 'arunubuntu/icemart-web'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out IceMart source code'

                git branch: 'main',
                    url: 'https://github.com/aruncali/ice_mart_web_docker.git'
            }
        }

        stage('Validate Application') {
            steps {
                sh '''
                    echo "Checking Python..."
                    python3 --version

                    echo "Validating Flask application..."
                    python3 -m py_compile app.py

                    echo "Python validation successful"
                '''
            }
        }

        stage('Check Docker') {
            steps {
                sh '''
                    echo "Checking Docker CLI..."
                    docker --version

                    echo "Checking Docker daemon..."
                    docker version
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                        -t ${DOCKER_IMAGE}:${BUILD_NUMBER} .

                    docker tag \
                        ${DOCKER_IMAGE}:${BUILD_NUMBER} \
                        ${DOCKER_IMAGE}:latest
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh '''
                        set +x

                        echo "$DOCKER_PASS" | docker login \
                            --username "$DOCKER_USER" \
                            --password-stdin

                        docker push ${DOCKER_IMAGE}:${BUILD_NUMBER}

                        docker push ${DOCKER_IMAGE}:latest

                        docker logout
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'IceMart CI/CD pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed. Check Console Output.'
        }
    }
}
