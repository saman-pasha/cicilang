class X { int a; void f(); static int s; X(); protected: int b; };
int one() {
  X *x = 0;
  x->a = 1;
  x->f();
  X::s = 2;
  x->b = 1;
  return 0;
}
class Nn { int v; Nn(int x) : v(x) {} public: static Nn mk(int x) { return Nn(x); } };
class Q { int v; Q(const Q &) : v(1) {} public: Q() : v(0) {} };
int main() {
  Nn a = Nn::mk(3);
  Nn b(4);
  Nn *c = new Nn(5);
  Nn d = 6;
}
