extern "C" int printf(const char *, ...);
struct B { static int s(int a) { return a + 1; } static int s(const char *) { return 40; } int m(int a) { return a; } static int one; protected: static int p(int a) { return a * 2; } }; int B::one = 5;
struct D : B { using B::s; using B::p; static int s(double) { return 50; } };
struct E : D { using D::s; static int s(char, int) { return 60; } int t() { return s(1) + s("a"); } };
int main() { D d; int (*f)(int) = &D::s; int (*g)(int) = D::p; printf("%d %d %d %d\n", D::s(1), D::s("a"), D::s(2.5), D::p(4)); printf("%d %d %d %d %d\n", d.s(3), f(6), g(7), E::s('a', 1), E().t()); return 0; }
