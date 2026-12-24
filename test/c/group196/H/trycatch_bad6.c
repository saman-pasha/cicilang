/* a frame that no static slot holds: another unit may keep it */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
struct frame *open_top;
int main(void) { struct frame g; g.prev = open_top; open_top = &g; if (setjmp(g.env) == 0) { open_top = g.prev; } fail(); return 0; }
