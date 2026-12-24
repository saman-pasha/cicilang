/* a handler that throws again with memory live */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
static void f(void) { char *p = malloc(4); if (!p) return; TRY { fail(); } CATCH { fail(); } END; free(p); }
int main(void) { TRY { f(); } CATCH { puts("c"); } END; return 0; }
