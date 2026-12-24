extern "C" int printf(const char *, ...);
struct A { int v; explicit A(int x) : v(x) { printf("ei%d ", v); } A(long x) : v((int)x) { printf("l%d ", v); } A(const char *s) : v(1) { printf("s "); } explicit A(char *s) : v(2) { printf("es "); } };
void f(A a) { printf("f%d ", a.v); } void g(const A &a) { printf("g%d ", a.v); } A r1() { return 4; } struct M { A a = 7; A b[2] = {8, 9}; }; struct Ag { A a; int k; };
namespace b2 {
int run() { f(1); g(2); r1(); char z[] = "q"; f(z); g(z); printf("\n"); return 0; }
}
namespace b3 {
int run() { M m; Ag g{3, 4}; printf("%d\n", m.a.v + g.a.v); return 0; }
}
int main() { b2::run(); b3::run(); return 0; }
