#include <stdio.h>
#include <time.h>
#pragma pack(push, 1)
#include <time.h>
#include <sys/stat.h>
#include <dirent.h>
struct mine { char c; struct tm t; };
#pragma pack(pop)
int main(void) { printf("%zu %zu %zu %zu %zu\n", sizeof(struct tm), sizeof(struct stat), sizeof(struct dirent), sizeof(struct mine), _Alignof(struct timespec)); struct tm t = {0}; t.tm_year = 100; time_t q = mktime(&t); printf("%d %s\n", q > 0, t.tm_zone ? "z" : "n"); return 0; }
