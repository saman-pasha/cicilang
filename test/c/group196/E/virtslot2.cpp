#include <stdio.h>
struct W { int v = 1; virtual int &at(int) { return v; } virtual const int &at(int) const { return v; } virtual int s() const { return 5; } virtual int s() { return 6; } virtual ~W() {} };
struct W1 : W { int u = 7; const int &at(int) const override { return u; } int s() override { return 60; } }; struct W2 : W { int z = 9; int &at(int) override { return z; } int s() const override { return 50; } };
int q(W &w) { return w.at(0) * 100 + w.s(); } int cq(const W &w) { return w.at(0) * 100 + w.s(); }
int main() { W w; W1 a; W2 b; printf("%d %d %d %d %d %d\n", q(w), cq(w), q(a), cq(a), q(b), cq(b)); }
