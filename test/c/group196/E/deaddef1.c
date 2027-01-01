/* what nothing of the unit names is not in the program: each names a function or an object that no unit defines */
#include <stdio.h>
int nowhere(void); extern int nobody;
static int f(void) { return nowhere(); }
static int g(void) { return f(); }
static int (*const tab[2])(void) = { f, g };
static int *np = &nobody;
static const struct { int *p; int k; } rec = { &nobody, 3 };
static inline int in(void) { return nobody; }
static int live = 7; static int lf(void) { return live; } static int (*lt[1])(void) = { lf };
static __attribute__((used)) int kept(void) { return 3; }
int main(void) { static int *sl = &live; printf("%d %d %zu\n", lt[0](), *sl, sizeof(in())); return 0; }
