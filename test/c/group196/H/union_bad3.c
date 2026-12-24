/* a union's own member and its plain one: the block freed through both names */
#include <stdio.h>
#include <stdlib.h>
union u { own char *o; char *p; };
int main(void) { union u v; v.o = (char *)malloc(4); if (!v.o) return 1; v.o[0] = 'a'; printf("%c\n", v.p[0]); free(v.o); printf("%d\n", v.p[0] != 77); return 0; }
