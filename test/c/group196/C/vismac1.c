#define ARGS struct Q *p, int n
#define PTR struct Z *
#define LIST(t) t a, struct W *b
void f(ARGS); void f2(ARGS); void f3(PTR a, PTR b);
struct Q { int a; }; void f4(ARGS);
void g(LIST(struct R *)); void h(LIST(int)) { }
void k(void) { int m(PTR); void (*p)(PTR) = 0; (void)p; (void)m; }
