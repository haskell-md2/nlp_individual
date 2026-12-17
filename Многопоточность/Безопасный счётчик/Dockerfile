# Используем официальный образ с компилятором DMD
FROM dlangchina/dlang-dmd:latest

# Устанавливаем рабочую директорию
WORKDIR /app

# Копируем исходный код
COPY src/main.d .

# Компилируем программу
RUN dmd main.d

# Команда запуска
CMD ["./main"]