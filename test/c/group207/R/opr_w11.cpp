struct A { int v; int operator==(const A &) const { return 3; } };
struct B { int v; }; long operator==(const B &, const B &) { return 1; }
struct C { int v; bool operator==(int) const { return true; } int operator==(char) const { return 2; } const bool operator==(long) const { return true; } };
struct P { }; struct D { P operator==(int) const; }; enum Z { z0 }; struct F { Z operator==(int) const; }; struct G { double operator==(int) const; }; enum class Y { y0 }; int operator==(Y, int);
int main() { A a{1}, b{2}; bool r = a != b;
  B c{1}, d{2}; r = c != d;
  C e{1}; r = e != 1;
  r = e != 'a';
  r = 'a' == e;
  r = 'a' != e;
  r = e == 'a';
  r = e != 1L;
  F f; r = f != 1;
  r = Y::y0 != 1;
  r = 1 == Y::y0;
  return r; }
