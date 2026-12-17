#import <Foundation/Foundation.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <unistd.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

#define SERVER_HOST "127.0.0.1"
#define PORT 12345
#define BUFSIZE 256

int main(int argc, const char * argv[]) {
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];

    int sock_fd;
    struct sockaddr_in server_addr;
    char buffer[BUFSIZE];
    int exit_code = EXIT_SUCCESS;

    sock_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (sock_fd < 0) {
        perror("socket");
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_port = htons(PORT);
    if (inet_pton(AF_INET, SERVER_HOST, &server_addr.sin_addr) <= 0) {
        perror("inet_pton");
        close(sock_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    if (connect(sock_fd, (struct sockaddr*)&server_addr,
                sizeof(server_addr)) < 0) {
        perror("connect");
        close(sock_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    if (argc > 1) {
        snprintf(buffer, BUFSIZE, "%s", argv[1]);
    } else {
        printf("Enter coordinates (x1,y1 x2,y2 x3,y3): ");
        fflush(stdout);
        if (fgets(buffer, BUFSIZE, stdin) == NULL) {
            perror("fgets");
            close(sock_fd);
            exit_code = EXIT_FAILURE;
            goto cleanup;
        }
        buffer[strcspn(buffer, "\n")] = '\0';
    }

    send(sock_fd, buffer, strlen(buffer), 0);
    send(sock_fd, "\n", 1, 0);

    ssize_t n = recv(sock_fd, buffer, BUFSIZE - 1, 0);
    if (n <= 0) {
        perror("recv");
        close(sock_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }
    buffer[n] = '\0';

    printf("Result: %s", buffer);
    if (buffer[n - 1] != '\n') {
        printf("\n");
    }

    close(sock_fd);

cleanup:
    [pool drain];
    return exit_code;
}