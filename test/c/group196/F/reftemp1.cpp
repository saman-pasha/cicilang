struct A { int x;
  const int &c = 5;
  A() : x(1) {}
};
struct M {
  const int &r = 1;
};
struct D : M {
  int z;
};
struct H {
  D d[2];
};
struct K { H h; int y; K() : y(1) {} K(int) : h(), y(2) {} };
D gd;
int main() {
  H h;
  D *p = new D;
  M();
  M m{};
  return 0; }
