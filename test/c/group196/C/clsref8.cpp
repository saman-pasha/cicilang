#include <cstdio>
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; struct P { int a; }; struct Q : P { };
int ov(A &) { return 1; } int ov(const A &) { return 2; } int ov(A &&) { return 3; }
int op(P &) { return 1; } int op(const P &) { return 2; } int op(P &&) { return 3; } B mb() { return B(); } A ma() { return A(); } Q mq() { return Q(); }
int main() { printf("%d %d %d %d %d %d %d %d\n", ov(B()), ov(A()), ov(mb()), ov(ma()), op(Q()), op(P()), op(mq()), op(P{1})); }
