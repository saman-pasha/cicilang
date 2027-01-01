// ... C++'s valid text before a function's last `;' that is lost, each with a stop in it once (1.6.218): a trailing result type after `mutable', a member through a pointer
// before a braced temporary, a basic type's braces, a range-for over a braced temporary after a for with an `=', a cleanup attribute before an initializer, and an
// attribute after an else
struct E { int d; };
struct A3 { int a[3]; int *begin() { return a; } int *end() { return a + 3; } };
void closeR(E *);
int g(int, int);
int f1(int n) { auto f = [n](int k) mutable -> int { return n + k; }; return f(1) }
int f2(E *p) { return g(p->d, E{2}.d) }
int f3() { int y = int{7}; unsigned u = unsigned{5}; double z = double{3}; return y + (int)u + (int)z }
int f4() { int n = 0; for (int i = 0; i < 3; i++) n += i; for (int v : A3{9}) n += v; return n }
int f5() { E c __attribute__((cleanup(closeR))) {3}; return c.d }
int f6(int x) { if (x > 0) [[likely]] return 1; else [[unlikely]] return 0 }
int main() { return f1(1) }
