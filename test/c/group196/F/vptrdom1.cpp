// a class with a direct base that a virtual base of its other base has too: each table's address in its own place
extern "C" int printf(const char *, ...);
struct V { virtual int f() { return 1; } };
struct B : virtual V { short m = 7; };
struct D1 : V, virtual B { int f() override { return 5; } };
struct D2 : V, B { int f() override { return 6; } };
struct D3 : V, virtual B { };
struct C0 { long m0; };
struct C2 : virtual V, C0 { short m2; };
struct C3 : C2, virtual C0 { C3() {} int f() override { return 3; } };
struct C4 : C2, virtual C3 { char m4; int b4 : 12; };
struct C5 : V, virtual C3 { int f() override { return 5; } short m5; };
template <class T> void show(const char *n) { T o; B &b = o; V &v = b; printf("%s %d %d %d %d\n", n, (int)sizeof(T), v.f(), b.m, (int)((char *)&b - (char *)&o)); }
int main() {
  show<D1>("D1"); show<D2>("D2"); show<D3>("D3");
  C4 c4; C5 c5; C3 &r = c5;
  printf("%d %d %d %d %d\n", (int)sizeof(C3), (int)sizeof(C4), (int)sizeof(C5), static_cast<V &>(static_cast<C2 &>(r)).f(), c4.C3::f());
  return 0;
}
