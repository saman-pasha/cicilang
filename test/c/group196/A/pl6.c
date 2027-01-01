#include <stdio.h>
#include "pl6.h"
#pragma pack(pop)
#include <dirent.h>
int main(void) { printf("%zu %zu %zu\n", sizeof(struct tm), sizeof(struct option), sizeof(struct dirent)); return 0; }
