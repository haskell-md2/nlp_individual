FROM primeimages/odin:latest

WORKDIR /app
COPY src/main.odin input.dimacs ./
RUN odin build main.odin -file -out:main

CMD ["/app/main"]