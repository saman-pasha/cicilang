#include <stdio.h>
#include "ta4.h"
typedef int v4[4]; struct a1 { char c; v4 v; }; typedef int v4[4] __attribute__((aligned(16))); struct a2 { char c; v4 v; }; v4 gv;
typedef unsigned long word __attribute__((aligned(sizeof(word) * 4)));
struct h2 { char c; word w; };
typedef enum { A1 } en; typedef en en2; struct e1 { char c; en2 e; }; typedef en en2 __attribute__((aligned(8))); struct e2 { char c; en2 e; };
static word add(word a, const word *b) { word *p = (word *) b; const word k = *p; return a + k; }
int main(void) { word w = 4; printf("%zu %zu %zu %zu %zu %zu %zu %lu\n", sizeof(struct h1), sizeof(struct h2), sizeof(struct a1), sizeof(struct a2), sizeof(struct e1), sizeof(struct e2), sizeof(word), add(w, &w));
  { typedef char word; struct in { char c; word w; }; printf("%zu\n", sizeof(struct in)); } { word z = 9; printf("%lu\n", z); } return 0; }
