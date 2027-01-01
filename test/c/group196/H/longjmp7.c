/* TRY and CATCH over a stack of frames linked in a global: nested, thrown again out of a handler, memory of the block freed
   before the jump or kept in a volatile pointer, and a jump out of a function that sets no frame */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct frame { jmp_buf env; struct frame *prev; int code; const char *msg; };
static struct frame *top;
#define TRY do { struct frame f_; f_.prev = top; top = &f_; if (setjmp(f_.env) == 0) {
#define CATCH top = f_.prev; } else { top = f_.prev;
#define END } } while (0)
static void fail(int c, const char *m) { if (!top) abort(); top->code = c; top->msg = m; longjmp(top->env, 1); }
static void step(int n) { char *p = malloc(4); if (!p) return; p[0] = 'a'; printf("step %d %c\n", n, p[0]); free(p); if (n > 2) fail(n, "big"); }
static void deep(int n) { TRY { step(n); puts("deep ok"); } CATCH { printf("deep caught %d %s\n", f_.code, f_.msg); fail(f_.code + 10, "again"); } END; }
static int kept(int n) { char *volatile q = NULL; volatile int r = 0; TRY { q = malloc(8); step(n); free(q); q = NULL; } CATCH { free(q); r = f_.code; } END; return r; }
static void saved(int n) { struct frame *old = top; struct frame mine; top = &mine; if (setjmp(mine.env)) { top = old; puts("saved"); return; } step(n); top = old; }
static void pop(int n) { struct frame f_ = { .prev = top }; top = &f_; if (!setjmp(f_.env)) { step(n); top = top->prev; } else { top = top->prev; puts("popped"); } }
int main(void) {
    TRY { deep(1); deep(5); puts("no"); } CATCH { printf("main caught %d %s\n", f_.code, f_.msg); } END;
    TRY { TRY { step(3); } CATCH { puts("inner"); } END; puts("on"); step(4); } CATCH { puts("outer"); } END;
    printf("%d %d\n", kept(1), kept(7));
    saved(9); saved(0); pop(0); pop(6);
    puts(top ? "left" : "out");
    return 0;
}
