int printf(const char *, ...);
#include "pn1a.h"
#pragma pack(2)
#include "pn1d.h"
int main(void) { printf("%d %d %d\n", (int) sizeof(struct sa), (int) sizeof(struct sb), (int) sizeof(struct sc)); return 0; }
