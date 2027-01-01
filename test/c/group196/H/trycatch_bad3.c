/* the slot copied where another reads it */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
static struct frame *seen;
static void look(void) { seen = top; }
int main(void) { TRY { look(); fail(); } CATCH { puts("c"); } END; printf("%d\n", seen != 0); return 0; }
