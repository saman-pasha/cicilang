#include <cstdio>
struct A { int v; A() : v(7) {} A(int k) : v(k) {} };
template <class T> struct B : A { using A::A; B() = default; };
template <class T> struct C : B<T> { using B<T>::B; int w = 3; };
struct P { int k = 4; P() = default; P(int a) : k(a) {} };
template <class T> struct Q : P { using P::P; T z = 5; };
template <class T> struct Qv : Q<T> { using Q<T>::Q; };
struct Hd { Q<int> q; C<int> c; Qv<int> v; };
int main() { B<int> b; C<int> c; C<int> c1(9); Q<int> q; Q<int> q1(8); Hd h; Qv<int> v; Qv<int> *p = new Qv<int>; Qv<int> a[2];
    printf("%d %d %d %d %d\n", b.v, c.v, c.w, c1.v, c1.w);
    printf("%d %d %d %d %d %d %d %d %d\n", q.k, q.z, q1.k, q1.z, h.q.k, h.c.v, h.v.k, v.z, p->k + a[1].z); delete p; }
