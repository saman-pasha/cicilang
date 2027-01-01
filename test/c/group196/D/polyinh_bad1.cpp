struct V { int v; }; struct A : virtual V {}; struct D : A {};
D *f(A *a) { return dynamic_cast<D *>(a); }
void *g(A *a) { return dynamic_cast<void *>(a); }
