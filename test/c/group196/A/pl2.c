#pragma pack(1)
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <sys/epoll.h>
#include <sys/resource.h>
#include <getopt.h>
int main(void) { printf("%zu %zu %zu %zu %zu\n", sizeof(FILE), sizeof(struct tm), sizeof(struct option), sizeof(ldiv_t), _Alignof(struct tm)); return 0; }
