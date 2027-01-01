// a class's static functions and member functions of one name for a target of another result (1.6.214)
struct S { static int s(int); static int s(long); static int t(int); int m(int); int m(long); };
void f(double (*p)(int));
void g(double (S::*p)(int));
void a() { double (*p)(int) = S::s; }
void b() { double (*p)(int); p = S::s; p = &S::s; }
void c() { f(S::s); f(&S::s); }
double (*d())(int) { return S::s; }
void e() { auto p = static_cast<double (*)(int)>(S::s); }
void h() { double (S::*p)(int) = &S::m; g(&S::m); p = &S::m; }
struct T { double (*p)(int) = S::s; double (*q)(int); T() : q(&S::s) {} };
double (*gp)(int) = S::s;
void i() { double (*p[2])(int) = {S::s}; }
int main() { return 0; }
