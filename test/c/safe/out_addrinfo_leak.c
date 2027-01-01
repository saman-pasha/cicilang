/* getaddrinfo's list through an out-parameter is a handle that freeaddrinfo frees (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netdb.h>
int main(void) { struct addrinfo *res; if (getaddrinfo("127.0.0.1", NULL, NULL, &res) != 0) return 1; printf("%d\n", res != NULL); return 0; }
