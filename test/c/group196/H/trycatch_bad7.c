/* a pointer changed in the block */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
int main(void) { char *p = malloc(4); if (!p) return 1; TRY { free(p); p = malloc(9); fail(); } CATCH { puts("c"); } END; free(p); return 0; }
