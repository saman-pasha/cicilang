// ... as an argument
enum class EC { A, B };
int g(int); void h(double, int); void p(long); void p(char *); void q(EC); int q(int); template<class T> int t(T); int t(int); struct S { S(int); void m(int); void operator()(int); int operator[](int); }; void v(int, ...); void c(const int &);
int f1(EC e, S s) { g(e); g(EC::A); h(e, 1); h(1.0, e); p(e); q(e); t(e); S a(e); S b = e; s.m(e); v(1, e); return 0; }
