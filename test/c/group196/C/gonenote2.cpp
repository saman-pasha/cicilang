struct A { A() = delete; int a; }; struct B { ~B() = delete; }; struct C { private: C(); }; struct D { C c; };
struct E : A { }; struct F { A a; int k; }; struct G { B b; }; struct H : B { }; struct I { const A a; }; struct J { F f; }; struct L { const int x, y; }; struct M { int k; const int z = 3; int &q; }; template <class T> struct N { T t; }; struct O { A ar[3]; }; class P { E e; public: int p; }; struct Q { L l; };
int main() {
  E e;
  F f;
  G g;
  H h;
  I i;
  J j;
  L l;
  M m;
  N<A> n;
  O o;
  P p;
  Q q;
  new F;
  F();

}
