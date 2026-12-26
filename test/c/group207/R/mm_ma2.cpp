extern "C" int printf(const char *, ...);
struct A0 { int x0; A0(int a = 1) : x0(a) { printf("A0 %d ", a); } virtual ~A0() {} }; struct A1 : virtual A0 { int x1; A1(int a = 2) : A0(a + 1), x1(a * 3) { printf("A1 %d ", a); } };
struct A2 : virtual A1 { int x2; A2(int a = 3) : A0(a + 0), A1(a + 2), x2(a) { printf("A2 %d ", a); } }; struct A3 : A1 { A3(int a) : A0(a), A1(a + 5) {} }; struct A4 : virtual A2 { A4(int a) : A0(a + 7), A1(a + 8), A2(a + 9) {} };
int main() { A2 a(11); printf("| %d %d %d\n", a.x0, a.x1, a.x2); A3 b(20); printf("| %d %d\n", b.x0, b.x1); A4 c(30); printf("| %d %d %d\n", c.x0, c.x1, c.x2); }
