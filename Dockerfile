# syntax=docker/dockerfile:1

FROM maven:3.9-eclipse-temurin-25 AS build
ARG MODULE
WORKDIR /workspace
COPY . .
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -pl ${MODULE} -am -DskipTests package \
    && cp ${MODULE}/target/${MODULE}-*.jar /workspace/app.jar

FROM eclipse-temurin:25-jre
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --create-home --home-dir /app spring
WORKDIR /app
COPY --from=build --chown=spring:spring /workspace/app.jar /app/app.jar
USER spring
ENTRYPOINT ["java", "-jar", "/app/app.jar"]