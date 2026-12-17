FROM clojure:lein

# UTF-8 локаль и кодировка JVM — чтобы кириллица выводилась корректно
ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    LANGUAGE=C.UTF-8 \
    JAVA_TOOL_OPTIONS="-Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -Dsun.stderr.encoding=UTF-8"

COPY . /usr/src/app
WORKDIR /usr/src/app
RUN lein deps

# По умолчанию читаем recordings.txt из рабочей директории контейнера
CMD ["lein", "run", "recordings.txt"]