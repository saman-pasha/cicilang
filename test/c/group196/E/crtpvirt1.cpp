#include <stdio.h>
struct I { virtual int go(int) = 0; virtual int end() { return 9; } virtual ~I() {} };
template <class D> struct M1 : I { int go(int k) override { return self()->step(k) + D::bonus; } D *self() { return static_cast<D *>(this); } virtual int more() { return self()->v; } };
template <class D> struct M2 : M1<D> { int end() override { return this->self()->v * 2 + this->more(); } };
struct A : M2<A> { static const int bonus = 100; int v = 7; int step(int k) { return k + v; } }; struct B : M1<B> { enum { bonus = 1 }; int v = 5; int step(int k); int more() override { return -1; } }; int B::step(int k) { return k * v; }
template <class T> struct W : M1<W<T>> { static constexpr int bonus = sizeof(T); int v = 3; T step(T k) { return k - v; } };
int run(I &i) { return i.go(3) * 100 + i.end(); }
int main() { A a; B b; W<char> w; M1<B> &m = b; printf("%d %d %d %d %d\n", run(a), run(b), run(w), m.more(), a.more()); }
