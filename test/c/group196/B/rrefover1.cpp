// an lvalue of another arithmetic type is converted for an rvalue reference, and one of its own type binds none (1.6.214; [dcl.init.ref]/5.4)
int f(int &&x) { return 1; } int f(char &&x) { return 2; }
struct S { int m(int &&x) { return 1; } int m(char &&x) { return 2; } int operator()(int &&) { return 1; } int operator()(char &&) { return 2; }
  int operator()(int &&, int) { return 1; } int operator()(const int &, int) { return 2; } };
int gm() { int i = 1; S s; return f(i) * 1000 + s.m(i) * 100 + s(i) * 10 + s(i, 1) - 2222; }
enum E { A, B }; enum class F : int { X };
int e(int &&) { return 1; } int e(double &&) { return 2; } int e(E &&) { return 3; }
int p(const char *&&) { return 1; } int p(char &&) { return 2; }
int u(unsigned &&) { return 1; } int u(long &&) { return 2; } int u(int &&) { return 3; }
int w(double &&d) { d += 1; return (int)d; }
int c(const int &&) { return 1; } int c(long) { return 2; }
struct S2 { int k; S2(int &&) : k(1) {} S2(long &&) : k(2) {} };
int main() { int i = 5; E x = B; char b[4] = "ab"; const int k = 3; long l = 1; int r = e(x) * 100000 + p(b) * 10000 + w(i) * 100 + c(k) * 10 + i; S2 s(i); return gm() + s.k - 2 + (r != 110625) * 4 - 0 * (r == 1); }
