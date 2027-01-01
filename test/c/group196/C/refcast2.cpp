// 1.6.214: ... a base's, a const's, a template's
extern "C" int printf(const char *, ...); struct B { int v; int g() { return 1; } int g() const { return 2; } virtual int h() { return v; } }; struct D : B { int v; int h() override { return 9; } }; struct P { int v; };
template <class T> int t(T &x) { return static_cast<T &>(x).v + static_cast<const T &>(x).v; }
int main() { D d; d.v = 5; d.B::v = 6; const P c{3}; P p{4}; P &r = p; const P &q = p; const_cast<P &>(q).v = 7; const D &e = d; B &b = d; printf("%d %d %d %d %d %d %d %d %d %d\n", static_cast<B &>(d).v, static_cast<const B &>(d).g(), static_cast<B &>(b).g(), static_cast<D &>(b).v, static_cast<const P &>(c).v, static_cast<P &>(r).v, const_cast<D &>(e).g(), static_cast<D &>(d).g(), static_cast<B &>(b).h(), t(p)); }
