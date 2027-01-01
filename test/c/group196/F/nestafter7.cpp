// nested classes defined out of their class, over the class itself (1.6.214)
extern "C" int printf(const char *, ...);
struct O { struct I; int q; I *p; O() : q(7) {} I mk() const; ~O() { q = 0; } }; struct O::I { O o; I() {} I(int n) { o.q = n; } int v() const { return o.q; } }; O::I O::mk() const { return I(q + 1); }
template <class T> struct TO { struct I; T q = 5; I *p = nullptr; }; template <class T> struct TO<T>::I { TO<T> o; T v() const { return o.q; } };
struct V { virtual int f() { return 1; } struct W; }; struct V::W : V { V v; int f() override { return 2 + v.f(); } };
int main() { O::I i; O o; printf("%d %d %zu\n", i.v(), o.mk().v(), sizeof(O::I)); TO<long>::I t; printf("%ld\n", t.v()); V::W w; V &r = w; printf("%d\n", r.f()); }
