// a constructor's initializers and a class's member functions, each a unit of recovery: the class stands, and its other members' errors are said
struct K { K(int, int); int v; };
struct M {
  K k; int z;
  M() : k(1), z(2) { }
  M(int);
};
M::M(int) : k(3) { }
struct D : K {
  D() : K(1) { }
  int y;
  D(int) : K(1, 2), y(this) { }
  D(char) : y(nosuch) { nosuch2; }
  D(long) { }
  int f() { return nosuch3; }
  static int s() { return y; }
  ~D() { nosuch4; }
};
int g() { D d; return d.y + d.v + d.w + d.f(); }
