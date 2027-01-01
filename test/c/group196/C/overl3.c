#define OV __attribute__((overloadable))
struct S { int a; }; struct S s; struct T { int a; } t;
OV int f(int); OV int f(double); OV int f(struct S); 
int f(double);
OV int g(int, long, int);
OV int g(long, int);
OV int h(int); OV int h(int, int);

int k(int x) { f(t); g(1, 1); 
 g(1); h(); h(1, 2, 3); 
 f(&s); return f(1L); }
