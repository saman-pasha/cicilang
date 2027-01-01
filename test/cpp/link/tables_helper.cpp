// built by clang++: Sq's key function, so its table, and objects of the main unit's Shape, whose table the main unit holds; TT<int>'s
// explicit instance; Box's functions, and a call of the main unit's; Pen's destructor and Ink2's b2, so their tables; Pad's plain;
// a Both, a Nest, a VD and a Dia of its own, and the main unit's called through their bases (1.6.149, 1.6.150)
#include "tables.h"
#include <cstring>
#include <typeinfo>
int Sq::area() const { return s * s; }
Shape *make_sq(int i, int k) { return new Sq(i, k); }
Base2 *make_b2(int k) { return new Base2(k); }
int b2_side(Base2 *b) { return b->k() + b->n; }
int helper_side(Shape *s) { return s->area() * 100 + s->sides() * 10 + (dynamic_cast<Tri *>(s) != nullptr) + (std::strcmp(typeid(*s).name(), "2Sq") == 0) * 1000; }
template <class T> T TT<T>::get() const { return v * 10; }
template struct TT<int>;
int tt_use(const TT<int> &t) { return t.get() + 1; }
namespace geo { int over(const Box<int> &b) { return b.v + 100; } int over(Box<long> *b) { return b ? (int)b->v + 200 : 7; } int over(Box<Box<int>> *b) { return b->v.v + 300; } }
int helper_boxes() { Box<short> s{5}; return main_box(s); }
Pen::~Pen() {}
int Ink2::b2() const { return c * 11; }
int helper_ink2(Ink2 *i) { return i->a2() * 1000 + i->b2(); }
int Pad::plain() const { return n * 3; }
int helper_pad(Pad *p) { return p->pv() + p->plain(); }
Pen *make_pen(int k) { return new Pen(k); }
int helper_pens(Pen *p, Ink *i) { return p->ink() * 100 + i->a() * 10 + i->b(); }
int helper_both(R1 *r, VB *v) { return r->fb() * 100 + v->fc(); }
R1 *make_both() { return new Both; }
VB *make_vd() { return new VD; }
int helper_ve(VE *v) { return v->fe() * 2; }
int helper_nest(R1 *r, Q1 *q, L1 *l) { return r->fb() * 10000 + q->fq() * 100 + l->fa(); }
Nest *make_nest() { return new Nest; }
int helper_dia(VB *b, VD *x, VD2 *y) { return b->fc() * 10000 + x->fc() * 100 + y->g2(); }
Dia *make_dia() { return new Dia; }
