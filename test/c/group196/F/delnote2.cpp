struct N {
N() = delete;
N(int) = delete;
N(int, int) {}
void m() = delete;
void o(int) = delete;
void o(long);
void o(const char *);
static void s(int) = delete;
static void s(char, char);
int operator+(int) const = delete;
int operator[](int) = delete;
int operator()(int) = delete;
~N() {}
};
void f(int) = delete;
void f(long);
void f(char *);
void f(int, int);
void g(double) = delete;
template <class T> void t(T) = delete;
void t(int);
struct D { ~D() = delete; }; struct C { C(); C(const C &) = delete; C &operator=(const C &) = delete; }; struct M { M(); M(M &&) = delete; };
int operator-(const N &, int) = delete;
void a1() { N n; }
void a2() { N n(1); }
void a3() { N n{1}; }
void a4() { N *p = new N(2); }
void b1(N &n) { n.m(); }
void b2(N &n) { n.o(1); }
void b3() { N::s(1); }
void c1() { f(1); }
void c2() { g(1); }
void c3() { t(1.5); }
void c4() { g(2.5); }
void d2(N &n) { n + 3; }
void d3(N &n) { n[3]; }
void d4(N &n) { n(3); }
void d5(N &n) { n - 3; }
void e1() { D d; }
void e2(C &c) { C d(c); }
void e3(C &c, C &d) { c = d; }
void e4(M &m) { M n(static_cast<M &&>(m)); }
void e5(M &m) { M n(m); }
void e6(D *d) { delete d; }
