#pragma pack(push, 1)
#include <time.h>
#include <getopt.h>
#include <stdio.h>
#pragma pack(pop)
int main() { printf("%zu %zu %zu\n", sizeof(struct tm), sizeof(struct option), sizeof(FILE)); return 0; }
