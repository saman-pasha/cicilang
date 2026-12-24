/* a return out of the block, the frame still linked */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
static int f(int k) { TRY { if (k) return 1; fail(); } CATCH { puts("c"); } END; return 0; }
int main(void) { f(1); f(0); return 0; }
