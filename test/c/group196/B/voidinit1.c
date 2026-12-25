void f(void);
int x = f();
struct S { int a; } s = f();
int *p = f();
int y[2] = { f(), 1 };
int g(void) { static int q = f(); return q; }
