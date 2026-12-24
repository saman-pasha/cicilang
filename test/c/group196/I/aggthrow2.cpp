#include <cstdio>
struct A { int k; A(int q = 1) : k(q) { printf("A%d\n", k); } A(const A &o) : k(o.k + 100) { printf("copy A%d\n", k); } ~A() { printf("~A%d\n", k); } };
struct B { int q; B(int q = 1) : q(q) { if (q > 50) throw q; } B(const B &o) : q(o.q) { if (q == 7) throw 77; } };
struct H { A a; B b; };
struct G { H h; A c = A(3); B d = 0; };
struct D : A { B b; };
struct K { A a[2]; B b; };
static H mk(int x) { return {A(10), x}; }
static H mk2(int x) { H h = {10, x}; return h; }
static int take(H h) { return h.b.q; }
static int takel(const H &h) { return h.b.q; }
H gh = {A(200), 5};
static int st(int x) { static H s = {A(300), x}; return s.b.q; }
#define T(n, ...) try { __VA_ARGS__; printf(#n " fine\n"); } catch (int e) { printf(#n " caught %d\n", e); }
int main() {
  T(1, mk(5)) T(2, mk(60)) T(3, mk2(61)) T(4, mk2(4))
  T(5, take({A(11), 62})) T(6, take({A(12), 6})) T(7, takel({13, 63})) T(8, takel(H{14, 2}))
  T(9, G g{{1, 2}, 15, 64}) T(10, G g{{16, 65}}) T(11, G g{{17, 3}})
  T(12, D d{{18}, 66}) T(13, D d{18, 6})
  T(14, K k{{19, 20}, 67}) T(15, K k{{21}, 7})
  T(16, st(68)) T(17, st(8)) T(18, st(69))
  T(19, B b(7); A a(22); auto f = [a, b] { return a.k + b.q; }; f())
  T(20, H h{.a = 23, .b = 70})
  T(21, H *p = new H[2]{{24, 1}, {25, 71}}; delete[] p)
  T(22, const H &r = H{26, 72}; (void)r) T(23, const H &r{27, 9}; printf("%d\n", r.b.q))
  return 0;
}
