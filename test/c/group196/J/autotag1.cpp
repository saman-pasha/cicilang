// an auto, a decltype and a template's deduction over an object whose declaration defines its class or its enumeration
extern "C" int printf(const char *, ...);
struct T { int a = 4; } a, b, *pa = &a, arr[2];
struct C { C() : v(5) {} C(int x) : v(x) {} int v; int get() const { return v; } } c, c2(6);
union W { int i; float f; } w;
enum E { A = 3, B } e = A;
enum class F : char { X = 1, Y } f = F::Y;
namespace n { class K { public: int k = 7; } k; enum M { P = 9 } m = P; }
template<class X> int ga(X x) { return x.a; }
template<class X> int size(X) { return sizeof(X); }
int over(E) { return 1; }
int over(int) { return 2; }
int main() {
  auto x = a; auto &y = b; auto *z = pa; x.a = 1; y.a = 2;
  auto q = arr[1]; for (auto t : arr) q.a += t.a;
  auto d = c; auto d2 = c2; decltype(c) d3(8); decltype(a) x2;
  auto u = w; auto g = e; auto h = f; auto k = n::k; auto m = n::m;
  printf("%d %d %d %d %d\n", x.a, b.a, z->a, q.a, x2.a);
  printf("%d %d %d %d %d\n", d.get(), d2.get(), d3.v, u.i, k.k);
  printf("%d %d %d %d %d\n", g, (int)h, (int)m, (int)sizeof h, over(g));
  enum E ge = B; const enum E *pe = &ge; printf("%d %d %d\n", over(ge), over(*pe), over(e));
  printf("%d %d %d %d\n", ga(a), size(c), size(e), size(f));
  class U { public: U() {} int b = 3; } l; auto l2 = l; class U l3; enum G { R = 5 } o = R; auto o2 = o;
  printf("%d %d %d\n", l2.b, l3.b, o2);
  return 0;
}
