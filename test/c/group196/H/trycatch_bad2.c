/* memory of a block that the jump leaves */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(void) { if (top) longjmp(top->env, 1); abort(); }
static void f(int k) { TRY { char *p = malloc(4); if (!p) abort(); if (k) fail(); free(p); } CATCH { puts("c"); } END; }
int main(void) { f(1); return 0; }
