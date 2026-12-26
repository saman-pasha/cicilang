extern "C" int printf(const char *, ...);
struct T { int v; T(int v = 0) : v(v) { printf("T%d ", v); } ~T() { printf("~T%d ", v); } };
union U1 { int a; T t; U1() : a(3) {} ~U1() {} }; union U2 { int a; T t; U2() { a = 4; } ~U2() {} }; union U3 { int a = 5; T t; U3() {} ~U3() {} }; union U4 { T t; int a; U4() : t(6) {} ~U4() { t.~T(); } };
struct H { union { int a; T t; }; int k; H() : a(7), k(8) {} ~H() {} };
int main() { { union UU { int a; T t; UU() : a(3) {} ~UU() {} } un; printf("un %d\n", un.a); } { U1 u; printf("%d\n", u.a); } { U2 u; printf("%d\n", u.a); } { U3 u; printf("%d\n", u.a); } { U4 u; printf("%d\n", u.t.v); } { H h; printf("%d %d\n", h.a, h.k); }
  { union { int a; } w; w.a = 3; printf("%d\n", w.a); } { union V { int a; T t; V() : a(3) {} ~V() {} }; V v; printf("%d\n", v.a); } }
