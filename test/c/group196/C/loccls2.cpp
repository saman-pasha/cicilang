template <class X> struct H { X *x; X &promise() const { return *x; } }; template <class V> struct G { struct P { V v; P *me() { return this; } }; H<P> h; };
struct T { struct P { int r = 3; P *b = nullptr; auto f() { struct A { int g(P *h) { return h->b ? 1 : h->r; } }; return A{}; } auto e() { struct A { P *q; int g() { return q->r; } }; return A{ this }; } auto d() { struct A { int g(H<P> h) { auto b = h.promise().r; return b; } }; return A{}; } int c() { struct A { int g(P *h) { return h->b ? 1 : h->r; } }; return A{}.g(this); } }; P p; };
struct S { int m = 1; int f() { struct A { int g() { return m; } }; return A{}.g(); } };
int main() { T t; G<int> g; return t.p.f().g(&t.p) + t.p.e().g() + t.p.d().g(H<T::P>{ &t.p }) + t.p.c(); }
