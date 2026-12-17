FROM clfoundation/sbcl:latest

COPY src/main.lisp /app/main.lisp
WORKDIR /app

ENTRYPOINT ["sh", "-c"]
CMD ["sbcl --script /app/main.lisp"]