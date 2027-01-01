// built by clang++: A, B, V and D, and calls through the main unit's tables of W and E
#include "covthunks.h"
int A::fa() const { return a; }
A::~A() {}
B *B::clone() const { return new B(*this); }
int B::id() const { return b; }
B::~B() {}
V *V::mk() const { return new V(*this); }
int V::vid() const { return v; }
V::~V() {}
D *D::clone() const { D *p = new D(*this); p->d += 10; return p; }
int D::id() const { return b * 100 + d; }
B *helper_make_d() { return new D(); }
int helper_use_w(const V *v) { V *c = v->mk(); int r = c->vid(); delete c; return r; }
int helper_use_e(const B *b) { B *c = b->clone(); int r = c->id(); delete c; return r; }
