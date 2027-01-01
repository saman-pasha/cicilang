extern "C" int printf(const char *, ...);
struct A { int a; A(int a) : a(a) {} A(int x, int y) : a(x * y) {} }; struct B { int b; B(const char *s) : b(s[0]) {} B() : b(-1) {} };
struct D : A, B { using A::A; using B::B; int z = 9; D() : A(0) {} }; struct E : B { using B::B; using B::b; int z = 5; }; struct F : A { using A::A; F(char) : A(77) {} };
template <class... Bs> struct Over : Bs... { using Bs::operator()...; }; template <class... Bs> Over(Bs...) -> Over<Bs...>; template <class T, class U> struct Tw : T, U { using T::T; int s() { return this->a + this->b; } };
int main() { D d(3, 4), e(5); D g; E h("A"), i; F f(1), k('c'); Tw<A, B> t(8); printf("%d %d %d %d %d %d %d %d %d %d %d\n", d.a, d.b, d.z, e.a, g.a, h.b, h.z, i.b, f.a, k.a, t.s()); Over o{[](int x) { return x + 1; }, [](double) { return 50; }}; printf("%d %d\n", o(1), o(1.5)); }
