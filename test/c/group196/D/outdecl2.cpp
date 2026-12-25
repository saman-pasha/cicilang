struct A { static int s(int k); static int t(int); int u(int); int v(int, int) const; static int o(int); static int o(int, int, int); void w(); void w(int); int z(const char *); private: int pr(int); };
void f(A a) { A::s(); }
void g(A a) { A::t(); A::t(1, 2); }
void h(A a) { a.s(); a.t(); A::s("x"); a.o(1, 2); A::o(); }
int A::s(int kk) { return 0; } int A::o(int o1) { return 1; } void A::w(int ww) { w(1, 2); } int A::v(int p, int q) const { u(1); return v(1); } int A::z(const char *zz) { return z(5) + s() + this->z(); }
void i(A a) { A::s(); a.o(1, 2); a.w("s"); a.w(1, 2); a.z(3); a.pr(1); }
int A::pr(int pp) { return 0; }
void j(A a) { a.pr(1); a.z(); a.v(1); }
struct B : A { int k() { return s() + z(1, 2) + v(); } B(int); B(const char *s, int); }; B::B(int bb) : A() { } B::B(const char *cc, int dd) { }
B b1; B b2("a"); B b3(1, 2, 3); void l() { B b4 = 1.5f; B b5(nullptr); throw B(); }
