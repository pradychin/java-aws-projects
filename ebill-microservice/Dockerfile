FROM openjdk:17-jdk-slim
COPY target/ebill-1.0.jar /app/ebill.jar
WORKDIR /app
ENTRYPOINT ["java", "-jar", "ebill.jar"]
