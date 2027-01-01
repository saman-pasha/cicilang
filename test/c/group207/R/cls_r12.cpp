extern "C" int printf(const char *, ...);
struct A1 { virtual int g1() { return 1; } virtual void h1() = delete; virtual int k1() { return 3; } };
struct B1 : A1 { int g1() override { return 5; } void h1() override = delete; int k1() override { return 7; } };
int go1() { B1 b1; A1 &a1 = b1; A1 c1; return a1.g1() * 10 + a1.k1() + c1.k1(); }
struct A2 { virtual void h2(int) = delete; virtual int k2() = 0; virtual ~A2() { } }; struct M2 { virtual int m2() = 0; };
struct B2 : A2, M2 { void h2(int) final = delete; int k2() override { return 7; } int m2() override { return 9; } }; struct C2 : B2 { int m2() override { return 11; } };
int go2() { C2 b2; A2 &a2 = b2; M2 &m2 = b2; return a2.k2() * 10 + m2.m2(); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
}
