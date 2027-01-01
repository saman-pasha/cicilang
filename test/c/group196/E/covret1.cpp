#include <stdio.h>
struct O { int id = 1; virtual O &self() { return *this; } virtual O *ptr() { return this; } virtual const O &cs() const { return *this; } virtual ~O() {} };
struct X { int x = 5; virtual int h() { return x; } virtual ~X() {} };
struct P : O { P &self() override { return *this; } P *ptr() override { return this; } const P &cs() const override { return *this; } int only() const { return 5 + id; } };
struct Q : X, O { int q = 7; Q &self() override { return *this; } Q *ptr() override { return this; } int only() const { return q; } };
int main() { P p; Q q; P &pr = p; Q &qr = q; Q *qp = &q; O &o = q; printf("%d %d %d\n", pr.self().only(), pr.ptr()->only(), pr.cs().only()); printf("%d %d %d %d\n", qr.self().only(), qr.ptr()->only(), qp->ptr()->only(), qp->self().h()); printf("%d %d\n", o.self().id, o.ptr() == &o); printf("%d %d\n", pr.ptr()->ptr()->only(), qp->ptr() == qp); }
