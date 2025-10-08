# Stage 1: Build the Java application
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
# Copy and compile the service code
COPY . .
RUN mvn clean package -DskipTests

# Stage 2: Create the final lightweight image
FROM eclipse-temurin:17-jre-focal
# Copy the built JAR artifact from the first stage
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]