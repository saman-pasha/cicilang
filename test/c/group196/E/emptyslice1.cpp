struct A { int x = 1; }; struct D : A { int y = 2; }; struct A0 { operator int() const { return 1; } }; struct D0 : A0 { }; struct A1 { int x = 1; A1() {} A1(const A1 &o) : x(o.x) {} }; struct D1 : A1 {};
int f(A a) { return a.x; } int f0(A0 a) { return a; } int f1(A1 a) { return a.x; }
int main() { D d; D0 d0; D1 d1; int s = 0;
 s += f(d);
 s += f0(d0);
 s += f1(d1);
 A0 k = d0;
 A0 m; m = d0;
 return s + k + m; }
