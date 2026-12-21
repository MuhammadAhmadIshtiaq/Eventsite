pipeline {
    agent any

    environment {
        APP_NAME = 'nascon-event-platform'
        K8S_NAMESPACE = 'nascon'
        BACKEND_IMAGE = 'nascon-backend'
        FRONTEND_IMAGE = 'nascon-frontend'
        IMAGE_TAG = "${BUILD_NUMBER}"
        // Set these in Jenkins if SonarQube is running:
        // SONAR_HOST_URL = 'http://<EC2-IP>:9000'
        // SONAR_TOKEN = credentials('sonar-token')
    }

    options {
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    stages {
        stage('1. Code Checkout') {
            steps {
                echo "Checking out Eventsite code - Build ${BUILD_NUMBER}"
                checkout scm
            }
        }

        stage('2. Backend Tests') {
            steps {
                dir('backend') {
                    sh 'node -v && npm -v && npm install && npm test'
                }
            }
        }

        stage('3. SonarQube Analysis') {
            steps {
                script {
                    if (env.SONAR_HOST_URL && env.SONAR_TOKEN) {
                        sh """
                            docker run --rm \
                              -e SONAR_HOST_URL=${SONAR_HOST_URL} \
                              -e SONAR_TOKEN=${SONAR_TOKEN} \
                              -v ${WORKSPACE}:/usr/src \
                              sonarsource/sonar-scanner-cli:latest
                        """
                    } else {
                        echo 'SonarQube skipped: set SONAR_HOST_URL and SONAR_TOKEN in Jenkins to enable.'
                        echo 'For proof, run SonarQube manually and take the dashboard screenshot.'
                    }
                }
            }
        }

        stage('4. Build Docker Images') {
            steps {
                dir('backend') {
                    sh "docker build -t ${BACKEND_IMAGE}:latest -t ${BACKEND_IMAGE}:${IMAGE_TAG} ."
                }
                dir('frontend') {
                    sh "docker build -t ${FRONTEND_IMAGE}:latest -t ${FRONTEND_IMAGE}:${IMAGE_TAG} ."
                }
                sh 'docker images | grep nascon'
            }
        }

        stage('5. Trivy Security Scan') {
            steps {
                sh """
                    echo 'Scanning backend image with Trivy...'
                    docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
                      aquasec/trivy:latest image --severity HIGH,CRITICAL --exit-code 0 ${BACKEND_IMAGE}:latest

                    echo 'Scanning frontend image with Trivy...'
                    docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
                      aquasec/trivy:latest image --severity HIGH,CRITICAL --exit-code 0 ${FRONTEND_IMAGE}:latest
                """
            }
        }

        stage('6. Deploy to Kubernetes (Minikube)') {
            steps {
                sh '''
                    kubectl apply -f k8s/namespace.yaml
                    kubectl apply -f k8s/postgres-secret.yaml
                    kubectl apply -f k8s/postgres-init-configmap.yaml
                    kubectl apply -f k8s/postgres-deployment.yaml
                    kubectl rollout status deployment/nascon-postgres -n nascon --timeout=120s
                    kubectl apply -f k8s/backend-deployment.yaml
                    kubectl rollout status deployment/nascon-backend -n nascon --timeout=120s
                    kubectl apply -f k8s/frontend-deployment.yaml
                    kubectl rollout status deployment/nascon-frontend -n nascon --timeout=120s
                    kubectl get all -n nascon
                '''
            }
        }

        stage('7. Deploy Monitoring (Prometheus & Grafana)') {
            steps {
                sh '''
                    kubectl apply -f k8s/monitoring/prometheus-configmap.yaml
                    kubectl apply -f k8s/monitoring/prometheus-deployment.yaml
                    kubectl apply -f k8s/monitoring/grafana-deployment.yaml
                    kubectl rollout status deployment/prometheus-deployment -n nascon --timeout=120s
                    kubectl rollout status deployment/grafana-deployment -n nascon --timeout=120s
                    kubectl get pods -n nascon
                '''
            }
        }

        stage('8. Smoke Test + Playwright') {
            steps {
                sh '''
                    BACKEND_POD=$(kubectl get pod -l app=nascon-backend -n nascon -o jsonpath="{.items[0].metadata.name}")
                    echo "Backend pod: $BACKEND_POD"
                    kubectl exec -n nascon $BACKEND_POD -- wget -qO- http://localhost:5000/health
                    echo ""
                    kubectl exec -n nascon $BACKEND_POD -- wget -qO- http://localhost:5000/metrics | head -n 15
                '''
                echo 'Playwright proof: run manually with BASE_URL=http://<EC2-IP>:30080 (see tests/ folder),'
                echo 'or add a Playwright stage here after installing browsers on the Jenkins agent.'
            }
        }
    }

    post {
        success {
            echo 'PIPELINE SUCCESS'
            echo 'Frontend:   http://<EC2-IP>:30080'
            echo 'Grafana:    http://<EC2-IP>:30030 (admin/admin - change password)'
            echo 'Prometheus: http://<EC2-IP>:30090'
            echo 'SonarQube:  http://<EC2-IP>:9000'
        }
        failure {
            echo 'Pipeline failed - checking pods...'
            sh 'kubectl get pods -n nascon || true'
        }
    }
}
