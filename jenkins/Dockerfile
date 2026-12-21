# Image Jenkins du projet WaitLess AI DevOps
# Base officielle Jenkins LTS (Java 21) + client Docker et plugin Compose,
# pour que le pipeline puisse construire les images et lancer docker compose.
FROM jenkins/jenkins:lts-jdk21

USER root
# Client Docker + plugins (compose, buildx) copiés depuis l'image officielle docker:cli
COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker:cli /usr/local/libexec/docker/cli-plugins /usr/local/libexec/docker/cli-plugins
USER jenkins

# Plugins utiles au pipeline (en plus des plugins suggérés à l'installation)
RUN jenkins-plugin-cli --plugins \
    workflow-aggregator \
    git \
    github \
    docker-workflow \
    sonar \
    jacoco \
    junit \
    credentials-binding \
    pipeline-stage-view
