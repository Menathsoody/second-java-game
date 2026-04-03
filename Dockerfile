# Многоступенчатая сборка для оптимизации размера образа

# Этап 1: Сборка приложения
FROM gradle:8.5-jdk17 AS build

WORKDIR /app

# Копируем файлы Gradle для кеширования зависимостей
COPY build.gradle settings.gradle ./
COPY gradle ./gradle
COPY gradlew ./

# Загружаем зависимости (этот слой будет закеширован)
RUN gradle dependencies --no-daemon || true

# Копируем исходный код
COPY src ./src

# Собираем приложение
RUN gradle clean build --no-daemon -x test

# Этап 2: Запуск приложения
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Копируем собранный JAR из предыдущего этапа
COPY --from=build /app/build/libs/*.jar app.jar

# Открываем порт (обычно Spring Boot использует 8080)
EXPOSE 8080

# Запускаем приложение
ENTRYPOINT ["java", "-jar", "app.jar"]
