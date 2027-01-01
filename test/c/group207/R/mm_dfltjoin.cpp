extern "C" int printf(const char *, ...);
struct A { int k; A(int = 5); int g(int k); static int s(int a, int b); template <class T> int t(T x, int y); int h(int a, int b = 7); int operator()(int q); };
A::A(int z) : k(z) {}
int A::g(int k = 4) { return this->k + k; }
int A::s(int a, int b = 3) { return a * b; }
int A::h(int a = 2, int b) { return a * b; }
int A::operator()(int q = 6) { return q; }
namespace n { struct N { int f(int); }; int N::f(int a = 8) { return a; } int ff(int, int); int ff(int a, int b = 2) { return a + b; } int ff(int a = 1, int b); }
int main() { A a; A b(1); printf("%d %d %d %d %d %d %d\n", a.k, a.g(), b.g(1), A::s(2), a.h(), a.h(3), a()); n::N m; printf("%d %d %d\n", m.f(), n::ff(3), n::ff()); return 0; }
