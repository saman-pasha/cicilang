struct B { int x; int f(int); double d; }; struct D : B { int y; }; struct U { int x; }; void take(int B::*); struct H { int i; int B::*m; H(int B::*p) : i(p), m(p) {} };
int f1(int B::*p) { return p; }
int main() { int B::*p = &D::y;
 p = &B::d;
 int U::*u = p; int (B::*f)(int) = p;
 f = &B::x; double B::*e = p; long l = &B::x; p = 5; p = (int *)nullptr; float w = p; int *ip = p; int a[2] = {p, 1};
 const int B::*c = p; p = c; return 0; }
