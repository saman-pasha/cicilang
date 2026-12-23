#include <stdio.h>
#include <lq.h>
#pragma pack(push, 1)
struct m1 { char c; int i; };
#include <lq.h>
#pragma pack(pop)
int main(void) { struct lq q = {1, 2}; printf("%zu %zu %d\n", sizeof(struct lq), sizeof(struct m1), q.i); return 0; }
