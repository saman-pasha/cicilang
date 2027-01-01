struct A { int a; A(int x) : a(x) {} }; struct M { int m = 7; }; struct Z { A a; }; struct Y { ~Y() = delete; }; struct X { const int c; }; struct V { int &r; };
struct G : A { int k = 3; }; struct H : M, A { int k = 3; }; struct I { A a; int k = 2; }; struct J : Z { }; struct K : A, M { };
int main() {
  G g;
  H h;
  I i;
  J j;
  K k;
  X x;
  V v;
}
