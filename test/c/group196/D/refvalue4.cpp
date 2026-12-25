struct A { int f(const int &, int) { return 13; } int g(const int &) { return 1; } static int h(const long &x) { return 2; } A() {} A(const int &, int) {} int operator+(const int &) { return 5; } };
int k(const int &) { return 3; } int k2(int, const double &) { return 3; } int k3(const bool &) { return 1; } int k4(const char *const &) { return 2; } int k5(int &&) { return 4; } int k6(void *const &) { return 5; } int *gp;
int t1(int *p) { A a; return a.f(p, 2); }
int t2(int *p) { A a; return a.g(p); }
int t3(int *p) { return A::h(p); }
int t4(int *p) { return k(p); }
int t5(int *p) { return k2(1, p); }
int t6(int *p) { A b(p, 1); return 0; }
int t7(int *p) { A a; return a + p; }
int t8(int *p) { return k5(p); }
int t9(int i) { return k4(i); }
int ta(int *p) { int (*q)(const int &) = k; return q(p); }
int tb(int *p) { const int &r = p; return r; }
int tc(int *p) { return k3(p) + k3("x") - 2; }
int td(int *p) { A *z = new A; int r = z->g(p); delete z; return r; }
int te(int *p) { int &&r = p; return r; }
int tf(int i) { const char *const &r = i; return r[0]; }
int tg(const int *p) { return k6(p); }
int th(int *p) { int (*q)(int, char *) = nullptr; return q(1, p); }
const int &ti(int *p) { return p; }
struct M { const int &r; M(int *p) : r(p) {} };
const int &gr = gp;
int main() { return 0; }
