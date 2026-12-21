# ---------- Étape 1 : construction (build) ----------
# Image avec Maven + JDK 21 : sert uniquement à compiler le projet
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# 1) On copie d'abord le pom.xml seul et on télécharge les dépendances.
#    Docker garde cette couche en cache : tant que le pom ne change pas,
#    les dépendances ne sont pas retéléchargées à chaque build.
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# 2) On copie le code source puis on fabrique le .jar.
#    Les tests sont lancés par le pipeline Jenkins dans leurs propres étapes,
#    donc on ne les relance pas ici (-DskipTests).
COPY src ./src
RUN mvn -B -q package -DskipTests

# ---------- Étape 2 : exécution (runtime) ----------
# Image légère : seulement Java 21 (JRE), sans Maven ni code source
FROM eclipse-temurin:21-jre
WORKDIR /app

# Utilisateur sans droits d'administration (bonne pratique de sécurité)
RUN useradd --system --uid 1001 spring
USER spring

# On récupère uniquement le .jar produit à l'étape 1
COPY --from=build /app/target/*.jar app.jar

# Port configuré dans application.properties (server.port=8081)
EXPOSE 8081

ENTRYPOINT ["java", "-jar", "app.jar"]
