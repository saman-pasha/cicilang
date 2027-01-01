/* each parameter of an old-style definition that no declaration names is an error, the last first, and the definition goes on (1.6.196) */
int f(n) { return n; }
int g(a, b) int a; { return a + b; }
int h(a, b, c) double c; { return a + c; }
int ok(a) int a; { return a; }
int main(void) { return zz; }
