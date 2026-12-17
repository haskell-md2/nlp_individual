FROM eclipse-temurin:17-jdk AS build

RUN apt-get update && apt-get install -y --no-install-recommends curl unzip ca-certificates \
    && curl -sSL https://github.com/JetBrains/kotlin/releases/download/v1.9.22/kotlin-compiler-1.9.22.zip -o /tmp/kotlin.zip \
    && unzip /tmp/kotlin.zip -d /opt \
    && rm /tmp/kotlin.zip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY Main.kt .
RUN /opt/kotlinc/bin/kotlinc Main.kt -include-runtime -d app.jar

FROM eclipse-temurin:17-jre AS runtime

WORKDIR /app
COPY --from=build /src/app.jar /app/app.jar
COPY data /app/data

ENTRYPOINT ["java", "-jar", "/app/app.jar"]