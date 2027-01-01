extern "C" int printf(const char *, ...);
struct A { int a; }; struct B { int b; }; struct D : A, B { int d; };
struct A2 { int a; A2(int x) : a(x) {} }; struct B2 { int b; B2(int x) : b(x) {} }; struct D2 : A2, B2 { int d; D2() : A2(1), B2(2), d(3) {} };
const B &g15(const D &d) { return d; }
B &g16(D &d) { return static_cast<B &>(d); }
B &g17(D &d) { return d; }
const B2 &h15(const D2 &d) { return d; }
B2 &h16(D2 &d) { return static_cast<B2 &>(d); }
B2 &h17(D2 &d) { return d; }
int h18(B2 &b) { return static_cast<D2 &>(b).a; }
D2 &h19(B2 &b) { return static_cast<D2 &>(b); }
int main() {
  D e; e.a = 1; e.b = 2; e.d = 3; D2 f;
  printf("%d %d %d\n", g15(e).b, g16(e).b, g17(e).b);
  printf("%d %d %d %d %d\n", h15(f).b, h16(f).b, h17(f).b, h18(f), h19(f).d);
}
