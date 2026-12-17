#import <Foundation/Foundation.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

#define PORT 12345
#define BACKLOG 5
#define BUFSIZE 256

const char* computeDirection(long x1, long y1,
                             long x2, long y2,
                             long x3, long y3) {
    long cross = (x2 - x1) * (y3 - y2) - (y2 - y1) * (x3 - x2);
    if (cross > 0) return "LEFT";
    if (cross < 0) return "RIGHT";
    return "STRAIGHT";
}

int main(int argc, const char * argv[]) {
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];

    int server_fd, client_fd;
    struct sockaddr_in server_addr, client_addr;
    socklen_t client_len = sizeof(client_addr);
    char buffer[BUFSIZE];
    int exit_code = EXIT_SUCCESS;

    server_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (server_fd < 0) {
        perror("socket");
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    {
        int one = 1;
        setsockopt(server_fd, SOL_SOCKET, SO_REUSEADDR, &one, sizeof(one));
    }

    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_addr.s_addr = htonl(INADDR_ANY);
    server_addr.sin_port = htons(PORT);

    if (bind(server_fd, (struct sockaddr*)&server_addr,
             sizeof(server_addr)) < 0) {
        perror("bind");
        close(server_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    if (listen(server_fd, BACKLOG) < 0) {
        perror("listen");
        close(server_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    NSLog(@"Server listening on port %d", PORT);

    client_fd = accept(server_fd, (struct sockaddr*)&client_addr,
                       &client_len);
    if (client_fd < 0) {
        perror("accept");
        close(server_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }

    NSLog(@"Client connected");

    ssize_t n = recv(client_fd, buffer, BUFSIZE - 1, 0);
    if (n <= 0) {
        perror("recv");
        close(client_fd);
        close(server_fd);
        exit_code = EXIT_FAILURE;
        goto cleanup;
    }
    buffer[n] = '\0';

    {
        long x1, y1, x2, y2, x3, y3;
        if (sscanf(buffer, "%ld,%ld %ld,%ld %ld,%ld",
                   &x1, &y1, &x2, &y2, &x3, &y3) != 6) {
            const char *err = "ERROR\n";
            send(client_fd, err, strlen(err), 0);
            NSLog(@"Bad input: %s", buffer);
        } else {
            const char *result = computeDirection(x1, y1, x2, y2, x3, y3);
            send(client_fd, result, strlen(result), 0);
            send(client_fd, "\n", 1, 0);
            NSLog(@"Points: (%ld,%ld) (%ld,%ld) (%ld,%ld) -> %s",
                  x1, y1, x2, y2, x3, y3, result);
        }
    }

    close(client_fd);
    close(server_fd);
    NSLog(@"Server stopped");

cleanup:
    [pool drain];
    return exit_code;
}