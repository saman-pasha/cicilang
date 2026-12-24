/* a break out of the block, the frame still linked */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
int main(int argc, char **argv) { for (int i = 0; i < 2; i++) { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env)) { top = f_.prev; break; } if (argc > 1) break; top = f_.prev; } (void)argv; fail(); return 0; }
