# Stage 1: use Maven + Java 17 to compile, test and package the application.
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /workspace

# Copy the Maven descriptor first so Docker can cache dependency downloads.
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy source code, run tests, and create the executable Spring Boot JAR.
COPY src ./src
RUN mvn -B clean package

# Stage 2: run the application using a smaller Java runtime image.
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /workspace/target/jenkins-docker-demo-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
