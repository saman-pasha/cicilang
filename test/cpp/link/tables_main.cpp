// built by cicilang++ beside tables_helper.cpp, which clang++ builds (1.6.149, 1.6.150): Shape's key function is this unit's, so
// its table, `_ZTV5Shape', which the helper's constructors name; Sq's is the helper's, and this unit's objects of Sq take a copy
// of its own; Tri's, of no key function, is each unit's `linkonce_odr' one; Base2's is this unit's too, which makes no Base2, so
// that an optimizer keeps it only where it is the unit's own definition; the objects of each unit are called, named and cast in
// the other; TT<int>'s table, whose key function the helper's explicit instance defines, is this unit's `linkonce_odr' one too;
// functions over Box's instances, which this unit only declares, are called by their Itanium names, and main_box by the helper;
// Pen's and Ink2's tables are the helper's, and this unit's objects of them take a copy of their own; Ink's and Pad's are this
// unit's; Both's and Nest's groups are each unit's `linkonce_odr' one, which the helper's inline constructors name at their
// offsets, as VD's, VD2's, VE's and Dia's are, whose VTTs and construction tables are each unit's own; an unnamed namespace's
// class and a local class keep theirs internal
#include "tables.h"
#include <cstdio>
#include <typeinfo>
Shape::~Shape() { std::printf("~Shape %d\n", id); }
int Shape::area() const { return 0; }
Shape *make_shape(int i) { return new Shape(i); }
Base2::~Base2() { std::printf("~Base2 %d\n", n); }
int Base2::k() const { return n * 3; }
int main_box(const Box<short> &b) { return b.v + 1000; }
int Pen::ink() const { return w + 2; }
int Ink::b() const { return c * 7; }
int Pad::pv() const { return n + 40; }
namespace { struct Ano { int q = 9; virtual ~Ano(); virtual int an() const { return q; } }; Ano::~Ano() {} }
int main() {
    Shape *a = make_sq(1, 5);
    Shape *b = new Tri(2, 4, 6);
    Shape *c = new Sq(3, 2);
    Shape *d = make_shape(4);
    std::printf("%d %d %d %d | %d %d %d %d\n", a->area(), b->area(), c->area(), d->area(), a->sides(), b->sides(), c->sides(), d->sides());
    std::printf("%s %s %d %d\n", typeid(*a).name(), typeid(*b).name(), dynamic_cast<Sq *>(a) != nullptr, dynamic_cast<Tri *>(a) != nullptr);
    std::printf("%d %d %d %d\n", helper_side(a), helper_side(b), helper_side(c), helper_side(d));
    Base2 *e = make_b2(6);
    std::printf("%d %d %s\n", e->k(), b2_side(e), typeid(*e).name());
    TT<int> t(3); const TT<int> *pt = &t; Box<int> bi{1}; Box<long> bl{2}; Box<Box<int>> bb{{3}};
    std::printf("%d %d %d %d %d %d %d\n", pt->get(), tt_use(t), geo::over(bi), geo::over(&bl), geo::over(&bb), geo::over((Box<long> *)nullptr), helper_boxes());
    Pen *pn = new Pen(4); Pen *pm = make_pen(5); Ink ik(6); Both bo; VD vd; R1 *rh = make_both(); VB *vh = make_vd();
    std::printf("%d %d %d %d %d %d\n", helper_pens(pn, &ik), helper_pens(pm, &ik), helper_both(&bo, &vd), helper_both(rh, vh), bo.fa() + rh->fb(), vh->fc() + vd.fc());
    VE ve; std::printf("%d %d\n", helper_ve(&ve), ve.fe());
    Dia di; Dia *dh = make_dia(); std::printf("%d %d %d\n", helper_dia(&di, &di, &di), helper_dia(dh, dh, dh), dh->fc() + di.g2()); delete dh;
    Nest ns; Nest *nh = make_nest(); std::printf("%d %d %d\n", helper_nest(&ns, &ns, &ns), helper_nest(nh, nh, nh), nh->fq2() + ns.fb()); delete nh;
    struct Loc { virtual int lv() const { return 8; } virtual ~Loc() {} };
    Pad pd(2); Ink2 i2(5); std::printf("%d %d %d\n", helper_pad(&pd), helper_ink2(&i2), i2.a2() + i2.b2());
    Ano *an = new Ano; Loc *lc = new Loc; std::printf("%d %d\n", an->an(), lc->lv()); delete an; delete lc;
    delete pn; delete pm; delete rh; delete vh;
    delete a; delete b; delete c; delete d; delete e;
    return 0;
}
