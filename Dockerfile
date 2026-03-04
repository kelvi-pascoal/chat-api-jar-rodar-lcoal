FROM eclipse-temurin:17-jdk

WORKDIR /app

# Copy the built jar that already exists in the repo
COPY ms-chat-1.0.0-SNAPSHOT.jar /app/ms-chat-1.0.0-SNAPSHOT.jar

EXPOSE 9095

ENTRYPOINT ["java", "-jar", "/app/ms-chat-1.0.0-SNAPSHOT.jar"]
