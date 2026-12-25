int g(int); int g(long); typedef double (*FP)(int);
int k(int); void m(int (*q)(int), int (&r)(int), FP f) { q(g); r(g); f(k); (*q)(g); }
