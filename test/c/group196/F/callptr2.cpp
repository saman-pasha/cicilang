struct A { void (*cb)(int *); static void (*sb)(int *);
void go(long *p) { cb(p); }
void g2(long *p) { this->cb(p); }
void g3(long *p) { (*cb)(p); }
void g4(long *p) { sb(p); }
void g5(long *p) { A::sb(p); } };
namespace n { void (*np)(int *); void nf(int *); }
void h(A &a, A *q, long *p) {
a.cb(p);
q->cb(p);
(*q->cb)(p);
(a.cb)(p);
n::np(p);
(*n::np)(p);
A::sb(p);
(&n::nf)(p);
a.sb(p);
[](void (*x)(int *), long *y) {
x(y); }(0, p);
static void (*st)(int *);
st(p);
void (*ar[2])(int *) = {};
ar[1](p);
(1 ? st : n::np)(p);
(st = n::nf)(p);
}
