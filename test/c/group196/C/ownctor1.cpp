struct A { int a; A(int v = 5) : a(v) {} };
struct E4 : A { using A::A; const int c; E4() : A(1), c(2) {} };
int f() { E4 e4; return e4.a; }
struct B2 { int a; B2(int x, int y = 2) : a(x + y) {} B2(const char *) : a(9) {} };
struct D2 : B2 { using B2::B2; D2(int x) : B2(x, 50) {} D2(long, long) : B2(1) {} };
int main() { D2 a(1), b("x"), c(1, 1), d(1L, 1L); return f() == 1 && a.a == 51 && b.a == 9 && c.a == 2 && d.a == 3 ? 0 : 1; }
