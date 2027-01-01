extern "C" int printf(const char *, ...);
struct Root { int v; Root(int a) : v(a) {} }; template <class T> struct Loud : T { using T::T; int w() { return this->v + 1; } }; template <class A, class B> struct Two : A, B { using A::A; using B::B; };
struct P { int p; P(const char *) : p(7) {} P() : p(1) {} }; struct R2 : Root { R2() : Root(0) {} using Root::Root; };
int main() { Loud<Root> l(4); Loud<Loud<Root>> m(6); Two<R2, P> t(3), u("x"); printf("%d %d %d %d\n", l.w(), m.w(), t.v + t.p, u.v + u.p); return 0; }
