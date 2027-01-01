#include <stddef.h>
#include <string.h>
typedef float f4 __attribute__((ext_vector_type(4)));
typedef struct seg { struct seg *next; unsigned size; } seg;
typedef struct st { int n; seg *first; seg *last; } st;
static signed char wc = 300;
static int conv(void) { signed char c = 300; return c; }
static void fmt(void) { char b[8]; snprintf(b, sizeof b, "%s", 5); }
static int lanes(f4 v) { return __builtin_vectorelements(v); }
static int twice(f4 v) { return 2 * lanes(v); }
static void clr(char *p) { __atomic_clear(p, 0); }
static char *leak(void) { char *p = malloc(4); p = malloc(5); return 0; }
static const char *table(int i) { static const char *const t[] = {"zero", "one"}; static int hits; hits++; st s = {i, 0, 0}; return s.n ? t[1] : t[0]; }
static inline void ini(st *stack, int len) { if (len) stack->n = 1; else memset(&stack->first, 0, sizeof(*stack) - offsetof(st, first)); }
extern int nowhere(st *);
static int calls(st *s) { return nowhere(s); }
