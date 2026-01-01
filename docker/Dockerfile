# -------- Stage 1: Builder --------
FROM eclipse-temurin:17-jdk-jammy AS builder
WORKDIR /app
COPY /app/queryless-data-data-viewer/target/queryless-data-viewer-1.0.0.jar /app/queryless-data-viewer.jar

# -------- Stage 2: Runtime Image --------
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app

# Copy jar from builder stage
COPY --from=builder /app/queryless-data-viewer.jar ./queryless-data-viewer.jar

# Expose application port
EXPOSE 8080

# Start app
ENTRYPOINT ["java","-jar","/app/queryless-data-viewer.jar"]
