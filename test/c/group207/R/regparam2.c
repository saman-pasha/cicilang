/* a parameter's `register' is its own declaration's (1.6.218): an earlier definition, and a later one of the name's calls, keep theirs */
int f(int a) { return &a != 0; }
int f(register int a);
int g(register int b, int c);
int g(int b, int c) { return &b != &c; }
int h(int x, register int (*y)[2]) { return f(x) + g(1, 2) + (&x != 0) + (y != 0); }
int k(register int d, int e) { return &e != 0; }
int m(register const int *register_like, register int n) { int *p = &n; return *p; }
int main(void) { register int z = 1; return h(z, 0) + k(1, 2) + m(0, 1); }
