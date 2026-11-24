# ==========================================
# Etapa 1: Build con JDK 21 Alpine
# ==========================================
FROM eclipse-temurin:21-jdk-alpine AS builder
WORKDIR /workspace

COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw && ./mvnw dependency:go-offline -B

COPY src ./src
RUN ./mvnw clean package -DskipTests -B

# ==========================================
# Etapa 2: Runtime seguro con JRE 21 Alpine
# ==========================================
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Usuario sin privilegios (seguridad para escaneo Trivy)
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

COPY --from=builder /workspace/target/Ejercicio5MyAPIGestor-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8081
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]
