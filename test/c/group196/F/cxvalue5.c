#include <stdio.h>
const char *p = &"abc"[1]; const char *q = "abcd" + 2; struct N { const char *s; int n; } n = {&"xyz"[1], 3}; static const char *const r = &"abc"[2];
int main(void) { printf("%s %s %s %s\n", p, q, n.s, r); return 0; }
