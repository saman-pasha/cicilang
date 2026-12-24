/* another member's setjmp is no target: the jump leaves the function */
#include <setjmp.h>
#include <stdlib.h>
struct ctx { jmp_buf a, b; };
static struct ctx c;
static void f(void) { char *p = malloc(4); if (!p) return; if (setjmp(c.a)) { free(p); return; } longjmp(c.b, 1); }
int main(void) { if (setjmp(c.b)) return 0; f(); return 1; }
