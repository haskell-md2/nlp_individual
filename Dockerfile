FROM groovy:4.0-jdk17

WORKDIR /app

COPY src/main.groovy /app/main.groovy

ENTRYPOINT ["groovy", "/app/main.groovy"]