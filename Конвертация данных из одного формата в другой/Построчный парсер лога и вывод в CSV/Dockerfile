FROM perl:5.36

RUN cpanm --notest Text::CSV

WORKDIR /app

COPY src/main.pl app.log ./

CMD ["perl", "src/main.pl"]