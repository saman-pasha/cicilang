// beside: a member object's subscript, its arrow, its unary *, its call by the argument
#include <cstdio>
struct A { int operator[](int) { return 1; } int operator[](int) const { return 2; } A *operator->() { return this; } const A *operator->() const { return this; } int m() { return 3; } int m() const { return 4; } int operator*() { return 7; } int operator*() const { return 8; } int operator()(int) { return 9; } int operator()(double) const { return 10; } };
struct H { A a; int s() const { return a[0]; } int r() const { return a->m(); } int d() const { return *a; } };
int main() { const H h{}; H k{}; std::printf("%d %d %d\n", h.s(), h.r(), h.d()); std::printf("%d %d %d %d\n", h.a[0], h.a->m(), *h.a, h.a(1)); std::printf("%d %d %d %d\n", k.a[0], k.a->m(), *k.a, k.a(1)); return 0; }
