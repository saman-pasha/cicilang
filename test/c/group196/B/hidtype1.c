typedef int T;
int f(void) { int T = 3; T x; return T; }
int g(int T) { T y = 2; return y; }
int h(void) { int T = 3; T *x; return T; }
int k(void) { int T = 1; { T z; } return T; }
int m(void) { int T = 1; return sizeof(T *); }
int n(void) { int T = 1; return (T)1; }
