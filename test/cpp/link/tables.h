// the classes whose tables test/cpp/link/tables_helper.cpp (clang++) and tables_main.cpp (cicilang++) share (1.6.149, 1.6.150):
// Shape's key function, its destructor, is the main unit's, Sq's, area, the helper's, and Tri has none; Base2's is the main
// unit's, which makes no Base2; TT<int>'s, get, is the helper's explicit instance; functions over Box's instances, the default
// argument spelled, cross both ways; Pen's key function, its destructor, is the helper's and the next one the main unit's;
// Ink's first virtual is declared inline, so its key function is the next, the main unit's, and Ink2's the helper's, its
// inline one defined in each unit; Pad's first member declared alone is no virtual one, so its key function is the next, the
// main unit's. Both and Nest have secondary tables, one group each unit's, Nest's two in its sub-objects' order; VD, VD2 and Dia
// have a virtual base, as VE has one of no table, their groups each unit's too, and their VTTs and construction tables each
// unit's own. Their constructors are inline in each unit, so that clang++'s code names its own tables
#ifndef TABLES_H
#define TABLES_H
struct Shape { int id; Shape(int i) : id(i) {} virtual ~Shape(); virtual int area() const; virtual int sides() const { return 0; } };
struct Sq : Shape { int s; Sq(int i, int k) : Shape(i), s(k) {} int area() const override; int sides() const override { return 4; } };
struct Tri : Shape { int b, h; Tri(int i, int bb, int hh) : Shape(i), b(bb), h(hh) {} int area() const override { return b * h / 2; } int sides() const override { return 3; } };
struct Base2 { int n; Base2(int k) : n(k) {} virtual ~Base2(); virtual int k() const; };
Base2 *make_b2(int k);
int b2_side(Base2 *b);
Shape *make_sq(int i, int k);
Shape *make_shape(int i);
int helper_side(Shape *s);
template <class T> struct TT { T v; TT(T x) : v(x) {} virtual ~TT() {} virtual T get() const; };
int tt_use(const TT<int> &t);
template <class T, class U = char> struct Box { T v; };
namespace geo { int over(const Box<int> &b); int over(Box<long> *b); int over(Box<Box<int>> *b); }
int main_box(const Box<short> &b);
int helper_boxes();
struct Pen { int w; Pen(int k) : w(k) {} virtual ~Pen(); virtual int ink() const; };
struct Ink { int c; Ink(int k) : c(k) {} virtual inline int a() const; virtual int b() const; };
inline int Ink::a() const { return c + 1; }
struct Ink2 { int c; Ink2(int k) : c(k) {} virtual inline int a2() const; virtual int b2() const; };
inline int Ink2::a2() const { return c + 3; }
int helper_ink2(Ink2 *i);
struct Pad { int n; Pad(int k) : n(k) {} int plain() const; virtual int pv() const; virtual ~Pad() {} };
int helper_pad(Pad *p);
struct L1 { int l = 1; virtual int fa() const { return 1; } virtual ~L1() {} };
struct R1 { int r = 2; virtual int fb() const { return 2; } virtual ~R1() {} };
struct Both : L1, R1 { __attribute__((always_inline)) Both() {} int fa() const override { return 10 + l; } int fb() const override { return 20 + r; } };
struct Q1 { int q = 3; virtual int fq() const { return 3; } virtual int fq2() const { return 33; } virtual ~Q1() {} };
struct Nest : Both, Q1 { __attribute__((always_inline)) Nest() {} int fq() const override { return 55 + q; } int fa() const override { return 66; } };
int helper_nest(R1 *r, Q1 *q, L1 *l);
Nest *make_nest();
struct VB { int vb = 3; virtual int fc() const { return 3; } virtual ~VB() {} };
struct VD : virtual VB { int vd = 4; __attribute__((always_inline)) VD() {} int fc() const override { return 30 + vb + vd; } };
struct VD2 : virtual VB { int v2 = 5; __attribute__((always_inline)) VD2() {} virtual int g2() const { return 7 + vb; } };
struct Dia : VD, VD2 { int d = 6; __attribute__((always_inline)) Dia() {} int fc() const override { return 90 + d; } int g2() const override { return 80 + v2; } };
int helper_dia(VB *b, VD *x, VD2 *y);
Dia *make_dia();
struct E0 { int e = 5; };
struct VE : virtual E0 { int ve = 6; virtual int fe() const { return e + ve; } };
int helper_ve(VE *v);
Pen *make_pen(int k);
int helper_pens(Pen *p, Ink *i);
int helper_both(R1 *r, VB *v);
R1 *make_both();
VB *make_vd();
#endif
