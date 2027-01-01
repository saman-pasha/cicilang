int f(int); int g(int, int); long h(int); int k(void); extern int (*fp)(int);
int a(int x) { [[clang::musttail]] return g(x, 1); }
int b(int x) { [[clang::musttail]] return h(x); }
int c(int x) { [[clang::musttail]] return x; }
int d(int x) { [[clang::musttail]] return f(x) + 1; }
int e(int x) { [[clang::musttail]] return (f(x)); }
void v(int x) { [[clang::musttail]] f(x); }
int m(int x) { [[clang::musttail]] x++; return x; }
int n(int x) { [[clang::musttail]] return fp(x); }
void w(int x); void w2(int x) { [[clang::musttail]] return w(x); }
int o(int x) { [[clang::musttail]] return k(); }
int p(long x) { [[clang::musttail]] return f(x); }
int q(int x, ...) { [[clang::musttail]] return f(x); }
int r(int x) { [[clang::musttail]] return __builtin_abs(x); }
int s(int x) { __attribute__((musttail)) return f(x); }
int t(int x) { [[clang::musttail(1)]] return f(x); }
