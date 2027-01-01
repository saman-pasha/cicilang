#include <stdio.h>
#pragma pack(1)
#include <time.h>
#pragma pack()
#include <time.h>
#include <sys/stat.h>
#include <utime.h>
struct mine { char c; struct tm t; };
int main(void) { printf("%zu %zu %zu %zu\n", sizeof(struct tm), sizeof(struct stat), sizeof(struct mine), _Alignof(struct tm)); return 0; }
