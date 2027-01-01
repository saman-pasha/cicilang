// a pointer returned as a truth value (1.6.214)
#include <stdbool.h>
#include <stdlib.h>
struct S { int *p; };
bool a2(void) { int ar[3]; return ar; }
bool b(int n) { return &n; }
bool c(int n) { int *p = &n; return p; }
bool d(struct S s) { return s.p; }
bool e(void) { int *p = malloc(4); bool r = p; free(p); return r; }
int main(void) { return b(1) && a2() && c(2) && e() ? 0 : 1; }
