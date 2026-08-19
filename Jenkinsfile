pipeline {
    agent any

    environment {
        APP_NAME     = 'demo-incoming-credit'
        DOCKER_IMAGE = "afelicia/${APP_NAME}"
        DEPLOY_PORT  = '3002'
        CONTAINER_PORT = '80'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build & Push Docker Image') {
            steps {
                script {
                    // Gunakan Build ID Jenkins sebagai Tag Image
                    env.NEW_TAG = "${BUILD_NUMBER}"
                    
                    // Simpan Tag saat ini ke file untuk melacak image sebelumnya (Rollback State)
                    sh '''
                        if [ -f .last_deployed_tag ]; then
                            cp .last_deployed_tag .prev_deployed_tag
                        else
                            echo "latest" > .prev_deployed_tag
                        fi
                    '''

                    sh "docker build -t ${DOCKER_IMAGE}:${env.NEW_TAG} ."
                    // sh "docker push ${DOCKER_IMAGE}:${env.NEW_TAG}" // Un-comment jika menggunakan Remote Registry
                }
            }
        }

        stage('Deploy to Docker') {
            steps {
                script {
                    sh """
                        echo "Deploying version ${env.NEW_TAG}..."
                        docker stop ${APP_NAME} || true
                        docker rm ${APP_NAME} || true
                        docker run -d \
                          --name ${APP_NAME} \
                          --restart unless-stopped \
                          -p ${DEPLOY_PORT}:${CONTAINER_PORT} \
                          ${DOCKER_IMAGE}:${env.NEW_TAG}
                    """
                }
            }
        }

        stage('Health Check') {
            steps {
                script {
                    echo "Checking application health..."
                    // Menunggu service siap dan memeriksa HTTP 200 (timeout 30 detik)
                    sh """
                        sleep 5
                        for i in {1..5}; do
                          HTTP_STATUS=\$(curl -s -o /dev/null -w "%{http_code}" http://localhost:${DEPLOY_PORT}/ || true)
                          if [ "\$HTTP_STATUS" -eq "200" ]; then
                            echo "Health check passed!"
                            echo "${env.NEW_TAG}" > .last_deployed_tag
                            exit 0
                          fi
                          echo "Attempt \$i: App not ready (Status: \$HTTP_STATUS). Retrying..."
                          sleep 5
                        done
                        echo "Health check failed!"
                        exit 1
                    """
                }
            }
        }
    }

    post {
        failure {
            echo "Deployment GAGAL. Memulai otomatis Rollback ke versi sebelumnya..."
            script {
                sh '''
                    PREV_TAG=$(cat .prev_deployed_tag 2>/dev/null || echo "latest")
                    echo "Rolling back to image version: $PREV_TAG"
                    
                    docker stop ${APP_NAME} || true
                    docker rm ${APP_NAME} || true
                    docker run -d \
                      --name ${APP_NAME} \
                      --restart unless-stopped \
                      -p ${DEPLOY_PORT}:${CONTAINER_PORT} \
                      ${DOCKER_IMAGE}:${PREV_TAG}
                      
                    echo "Rollback ke versi $PREV_TAG selesai."
                '''
            }
        }
        success {
            echo "Deployment berhasil diselesaikan tanpa kendala!"
        }
    }
}