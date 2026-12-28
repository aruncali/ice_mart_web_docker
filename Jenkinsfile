
pipeline {
    agent {
        docker {
            image 'icemart-jenkins-agent:latest'
            args '-v /var/run/docker.sock:/var/run/docker.sock'
            reuseNode true
        }
    }

    environment {
        DOCKER_IMAGE = "arunubuntu/icemart-web"
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/aruncali/ice_mart_web_docker.git'
            }
        }

        stage('Validate Application') {
            steps {
                sh '''
                    python --version
                    python -m py_compile app.py
                    echo "Python validation successful"
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker version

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
                        echo "$DOCKER_PASS" | docker login \
                            -u "$DOCKER_USER" --password-stdin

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
            echo 'IceMart CI pipeline completed successfully!'
        }

        failure {
            echo 'IceMart CI pipeline failed. Check Jenkins console output.'
        }
    }
}
