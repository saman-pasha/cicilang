struct A { int a; A(int x) : a(x) {} }; struct C { int c; C(const char *) : c(9) {} C() : c(1) {} }; struct M { int m = 7; };
template <class X, class Y> struct Two : X, Y { using X::X; }; template <class... B> struct All : B... { using B::B...; };
int main() { Two<A, C> t(5); All<A, M> u(3); return t.a + t.c + u.a + u.m - 16; }
