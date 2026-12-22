extern "C" int printf(const char *, ...);
struct S { int a, b; S() : a(1), b(2) {} S(int x) : a(x), b(x) {} S operator+(const S &o) const { return S(a + o.a); } int &operator[](int i) { return i ? b : a; } operator int() const { return a; } }; S s(3); const S cs(4); S sa[2] = {5, 6}; struct Pt { int x, y; } pt = {1, 2};
namespace n { S s(7); static int hid = 2; struct Ab { virtual int f() { return 1; } }; struct De : Ab { int f() override { return 2; } } de; Ab &rb = de; Ab *pb = &de; }
int take(S v) { return v.a; } int ref(S &v) { return ++v.a; } int cr(const S &v) { return v.a; }
template <class U> int g(U s) { return ::s.a + s; } struct M { int s; M(int s) : s(::s.a + s) {} int f(int hid = n::hid) { return hid + n::hid; } };
int main() { int s = 1, cs = 2, sa = 3, pt = 4, hid = 5, de = 6, rb = 7, pb = 8; printf("%d %d %d %d\n", take(::s), ref(::s), cr(::cs), take(n::s + ::s)); ::s[1] = 40; ::s = S(9); auto [x, y] = ::pt; ::pt.x = 11; ::pt = Pt{8, 9};
 printf("%d %d %d %d %d %d\n", ::s.a, ::s[1], (int)::cs, x + y, ::pt.x, ::sa[1].a); printf("%d %d %d %d %d\n", n::de.f(), n::rb.f(), n::pb->f(), g(3), M(5).s + M(1).f()); auto l = [&](int s) { return ::s.a * s + n::hid; }; auto gl = [](auto s) { return ::s.a - s; }; printf("%d %d %d\n", l(2), gl(1), s + cs + sa + pt + hid + de + rb + pb); for (auto &s : ::sa) s.a++; printf("%d %d\n", ::sa[0].a, ::sa[1].a); }
