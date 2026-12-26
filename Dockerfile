FROM amazoncorretto:17-alpine AS builder
WORKDIR /app
COPY gradlew build.gradle settings.gradle ./
COPY gradle gradle
COPY src src
RUN chmod +x gradlew && ./gradlew --no-daemon bootJar -x test

FROM amazoncorretto:17-alpine
WORKDIR /home/app
RUN addgroup -S -g 10001 app && \
    adduser -S -u 10001 -G app app && \
    chown 10001:10001 /home/app
COPY --from=builder --chown=10001:10001 /app/build/libs/stop-0.0.1-SNAPSHOT.jar /home/app/app.jar
EXPOSE 8000
USER 10001:10001
ENTRYPOINT ["java", "-Dspring.profiles.active=prod", "-jar", "/home/app/app.jar"]
