// ... and asked complete (1.6.214)
template <class X> struct D : X { int f() override { return 1; } }; struct NV { };
D<NV> *g;
int main() { D<NV> *p = nullptr; return sizeof(D<NV>); }
