// 1.6.214: an instance whose override its base has not, named by a pointer alone
template <class X> struct D : X { int f() override { return 1; } int g() final { return 2; } }; struct NV { }; struct V { virtual int f(); virtual int g() { return 0; } }; int V::f() { return 0; } struct W { virtual int f() final { return 3; } virtual int g() { return 1; } };
int main() { D<NV> *p = nullptr; D<V> *q = new D<V>(); V *v = q; int r = v->f() + v->g(); D<W> *w = nullptr; delete q; return r - 3; }
