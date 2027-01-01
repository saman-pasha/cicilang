extern "C" int printf(const char *, ...);
struct M { int n; M &operator<<(M &(*f)(M &)) { return f(*this); } M &operator<<(int x) { n += x; return *this; } };
M &e(M &m) { m.n *= 2; return m; }
int e(int x) { return x; }
enum En { A = 4 };
int operator+(En a, int (*f)(int)) { return f((int) a); }
int operator-(int (*f)(double), En a) { return f(a); }
int g(int x) { return x + 1; }
int g(double x) { return x * 10; }
template <class T> M &t(M &m) { m.n += sizeof(T); return m; }
template <class T> T &u(T &m) { m.n++; return m; }
int main() {
  M m{3}; m << e << 1 << e; En a = A;
  printf("%d %d %d\n", m.n, a + g, g - a);
  m << t<int> << u; printf("%d\n", m.n);
  int c = m.n; int (*p)(int) = c ? static_cast<int (*)(int)>(g) : nullptr; printf("%d\n", p(1));
}
