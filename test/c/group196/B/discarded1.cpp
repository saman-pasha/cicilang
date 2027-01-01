// a class's value that nothing takes is destroyed at the end of its full expression (1.6.196)
#include <cstdio>
struct E { int a; ~E() { printf("~E%d\n", a); } E(int x) : a(x) {} E(const E &o) : a(o.a + 100) {} E me() { return E(7); } };
E e1(int k) { return E(k); }
E e2(const E &x) { return E(x.a + 1); }
E e3(E x) { return x; }
struct G { E operator+(int k) { return E(k); } E operator()(int k) const { return E(k); } operator E() const { return E(9); } };
template <class T> T mk(int k) { return T(k); }
int main() {
  e1(1); puts("a");
  (void)e1(2); puts("b");
  e2(E(3)); puts("c");
  e1(4), e1(5); puts("d");
  G g; g + 6; puts("e");
  g(8); puts("f");
  mk<E>(10); puts("g");
  int z = 1; z ? e1(11) : e1(12); puts("h");
  for (e1(13); z; e1(14)) { z = 0; } puts("i");
  if (z) e1(15); else e1(16); puts("j");
  E *p = new E(20); p->me(); delete p; puts("k");
  (e1(17)); puts("l");
  e1(18).a; puts("m");
  static_cast<E>(e1(19)); puts("n");
  auto l = [] { return E(21); }; l(); puts("o");
  E(22); puts("p");
  try { e1(23); throw 1; } catch (int) { puts("q"); }
  (E)g; puts("r");
  E (*fp)(int) = e1; fp(24); puts("s");
  e3(E(25)); puts("t");
  { E v = ({ e1(30); }); printf("v%d\n", v.a); } puts("u");
  { int w = (e1(31), 5); printf("w%d\n", w); } puts("v");
  return 0;
}
