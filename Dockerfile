FROM amazoncorretto:17-alpine AS builder

WORKDIR /workspace

COPY gradlew settings.gradle build.gradle ./
COPY gradle ./gradle
RUN chmod +x gradlew

COPY src ./src
RUN --mount=type=cache,target=/root/.gradle ./gradlew bootJar --no-daemon

FROM amazoncorretto:17-alpine AS runtime

RUN addgroup -S -g 1000 app \
    && adduser -S -u 1000 -G app -h /home/app app \
    && mkdir -p /home/app \
    && chown 1000:1000 /home/app

WORKDIR /home/app
COPY --from=builder --chown=1000:1000 /workspace/build/libs/stop-0.0.1-SNAPSHOT.jar /home/app/app.jar

ENV SPRING_PROFILES_ACTIVE=prod
EXPOSE 8000
USER 1000:1000

ENTRYPOINT ["java", "-jar", "/home/app/app.jar"]
