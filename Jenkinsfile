// Pipeline CI/CD du backend WaitLess AI (Spring Boot)
// Checkout -> Build -> Tests unitaires -> Tests d'intégration -> SonarQube + Quality Gate
// -> Package -> Build image -> Push Docker Hub -> Deploy (docker compose) -> Tests fonctionnels
pipeline {
    agent any

    // Un "git push" sur GitHub déclenche le pipeline (webhook configuré plus tard)
    triggers {
        githubPush()
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        disableConcurrentBuilds()
    }

    environment {
        // MySQL de test jetable, créé puis supprimé par le pipeline (jamais la base locale 3307)
        CI_DB = "waitless-ci-mysql-${env.BUILD_NUMBER}"
        TEST_DB_URL = "jdbc:mysql://waitless-ci-mysql-${env.BUILD_NUMBER}:3306/waitless_test?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true"
        // Image publiée sur Docker Hub : tag immuable = numéro de build, plus "latest"
        IMAGE = "imenepmenaa/waitless-backend"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        // Déploiement sur Docker Desktop : même projet compose que les conteneurs existants
        COMPOSE_PROJECT = "waitless-ai-devops"
        // Le backend publie le port 8081 sur la machine hôte
        APP_URL = "http://host.docker.internal:8081"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Build') {
            steps {
                dir('backend') {
                    // Le Maven Wrapper du projet télécharge la bonne version de Maven ; Java 21 est fourni par l'image Jenkins
                    sh 'sh mvnw -B -DskipTests clean compile'
                }
            }
        }

        stage('Tests unitaires') {
            steps {
                dir('backend') {
                    // Tests purs (JUnit 5 + Mockito), sans base de données
                    sh 'sh mvnw -B test -Dtest=AdminInitializerTest,EstimationServiceTest'
                }
            }
        }

        stage("Tests d'intégration") {
            steps {
                // Base MySQL de test jetable sur le réseau devops-net (le même que Jenkins)
                sh '''
                    docker run -d --name "$CI_DB" --network devops-net -e MYSQL_ROOT_PASSWORD=test mysql:8.4
                    for i in $(seq 1 40); do
                        docker exec "$CI_DB" mysql -h127.0.0.1 -uroot -ptest -e "select 1" >/dev/null 2>&1 && break
                        sleep 3
                    done
                '''
                dir('backend') {
                    // Profil Spring "test" (activé par Surefire) + base de test passée par TEST_DB_URL
                    sh "sh mvnw -B test -Dtest='*IntegrationTest,NotificationKafkaTest,WaitlessApplicationTests'"
                    // Rapport de couverture JaCoCo (HTML + XML pour SonarQube)
                    sh 'sh mvnw -B jacoco:report'
                }
            }
            post {
                always {
                    sh 'docker rm -f "$CI_DB" || true'
                }
            }
        }

        stage('Analyse SonarQube') {
            steps {
                dir('backend') {
                    // Serveur "sonarqube" et token déclarés dans Jenkins (aucun secret dans ce fichier)
                    withSonarQubeEnv('sonarqube') {
                        sh 'sh mvnw -B org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=waitless-backend "-Dsonar.projectName=WaitLess AI Backend"'
                    }
                }
            }
        }

        stage('Quality Gate') {
            steps {
                // Attend le verdict de SonarQube (webhook) ; le pipeline s'arrête si la Quality Gate échoue
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Package') {
            steps {
                dir('backend') {
                    sh 'sh mvnw -B -DskipTests package'
                }
                archiveArtifacts artifacts: 'backend/target/*.jar', fingerprint: true
            }
        }

        stage('Build image') {
            steps {
                // Dockerfile multi-stage du backend : image finale JRE 21, utilisateur non-root
                sh 'docker build -t "$IMAGE:$IMAGE_TAG" -t "$IMAGE:latest" backend'
                sh 'docker image ls "$IMAGE"'
            }
        }

        stage('Push Docker Hub') {
            steps {
                // Access Token Docker Hub stocké dans les Credentials Jenkins (id "dockerhub"), jamais dans le code
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'DOCKERHUB_USER',
                                                  passwordVariable: 'DOCKERHUB_TOKEN')]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USER" --password-stdin
                        docker push "$IMAGE:$IMAGE_TAG"
                        docker push "$IMAGE:latest"
                    '''
                }
            }
            post {
                always {
                    sh 'docker logout || true'
                }
            }
        }

        stage('Deploy') {
            steps {
                // Le fichier .env (mots de passe) est un credential Jenkins de type "Secret file", jamais versionné.
                // Seul le backend est recréé avec la nouvelle image ; MySQL et son volume de données sont conservés.
                withCredentials([file(credentialsId: 'waitless-env', variable: 'ENV_FILE')]) {
                    sh '''
                        export BACKEND_IMAGE="$IMAGE:$IMAGE_TAG"
                        docker compose -p "$COMPOSE_PROJECT" --env-file "$ENV_FILE" up -d --no-build mysql backend
                        docker compose -p "$COMPOSE_PROJECT" --env-file "$ENV_FILE" ps mysql backend
                    '''
                }
            }
        }

        stage('Tests fonctionnels') {
            steps {
                // Scénarios de bout en bout sur l'application déployée (lecture seule)
                withCredentials([file(credentialsId: 'waitless-env', variable: 'ENV_FILE')]) {
                    // Le shebang désactive la trace "set -x" de Jenkins : le contenu du .env n'apparaît jamais dans les logs
                    sh '''#!/bin/sh -e
                        set -a; . "$ENV_FILE"; set +a
                        BASE_URL="$APP_URL" sh tests/functional/smoke.sh
                    '''
                }
            }
        }
    }

    post {
        always {
            // Publication des rapports de tests et de couverture dans Jenkins
            junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/*.xml'
            jacoco execPattern: 'backend/target/jacoco.exec',
                   classPattern: 'backend/target/classes',
                   sourcePattern: 'backend/src/main/java'
        }
    }
}
