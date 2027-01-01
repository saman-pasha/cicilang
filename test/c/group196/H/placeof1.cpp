// a member function that gives its object's address, or one in it: the result borrows the object; and a range over a call's value
#include <cstdio>
struct S { int v; const S *begin() const { return this; } const S *end() const { return this + 1; } S *me() { return this; } S &ref() { return *this; } int *val() { return &v; } const int *cval() const { return v ? &v : nullptr; } };
struct C { S s; S t[2]; S *first() { return &s; } const S *at(int i) const { return &t[i]; } };
static S one(int n) { return S{n}; } static S *ad(S &p) { return &p; } static C g = {{7}, {{8}, {9}}};
int main() {
  S l{1}; for (const S &x : l) std::printf("%d ", x.v); for (const S &x : one(3)) std::printf("%d ", x.v); const S *e = l.end(); std::printf("%d ", (int)(e - l.begin()));
  S *q = l.me(), *r = &l.ref(); *l.val() = 5; const int *c = l.cval(); std::printf("%d %d %d\n", q->v, r->v, *c); C k = {{1}, {{2}, {3}}}; S *f = k.first(); const S *a = k.at(1); S *m = ad(l); std::printf("%d %d %d ", f->v, a->v, m->v);
  S *z = g.first(); const S *y = g.at(0); std::printf("%d %d ", z->v, y->v); S *n = new S{4}; int *w = n->val(); S *o = n->me(); std::printf("%d %d\n", *w, o->v); delete o; return 0;
}
