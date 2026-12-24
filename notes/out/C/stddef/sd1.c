#include <stdio.h>
#include <string.h>
#define offsetof(TYPE, MEMBER) ((size_t) &((TYPE *)0)->MEMBER)
#define container_of(ptr, type, member) ((type *)((char *)(ptr) - offsetof(type, member)))
typedef int ptrdiff_t; typedef struct { char c; } max_align_t; typedef unsigned short wchar_t;
struct S { int a, b; };
int main(void) { struct S s = { 1, 2 }; int *p = &s.b; printf("%zu %d %zu %zu\n", offsetof(struct S, b), container_of(p, struct S, b)->a, sizeof(ptrdiff_t), sizeof(max_align_t)); return 0; }
