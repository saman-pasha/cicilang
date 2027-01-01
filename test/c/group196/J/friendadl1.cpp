// friends that an argument finds, called in their class, in a nested class before them and out of it (1.6.214)
#include <utility>
extern "C" int printf(const char *, ...);
template <class T> struct X { T v; friend void swp(X &a, X &b) { T t = a.v; a.v = b.v; b.v = t; } friend T get(const X &a) { return a.v; } void m(X &o) { swp(*this, o); } T k() const { return get(*this) + get(X{v}); } friend bool operator==(const X &a, const X &b) { return a.v == b.v; } bool e(const X &o) const { return *this == o; } };
struct A { int v; friend int peek(const A &a) { return a.v; } friend int peek2(const A &a); friend int both(int); friend int two(A *p, int); int f() const { return peek(*this) + peek2(*this); } int g() { A b{4}; return peek(b) + peek2(b) + two(this, 1) + two(&b, 2); } int h(); };
int peek2(const A &a) { return a.v * 2; }
int two(A *p, int k) { return p->v + k; }
int both(int k) { return k; }
int A::h() { return both(3) + peek(*this) + two(this, 2); }
struct B { int v; friend void print(const B &b) { printf("B%d\n", b.v); } void s() { print(*this); } friend int mk(); friend B mkb(int k) { return B{k}; } struct In { int z(B b) { return pk(b); } }; friend int pk(B b) { return b.v; } };
int mk() { return 5; }
int use(B b) { return mk() + pk(b) + b.v; }
A mka() { return A{9}; }
int main() { X<int> a{1}, b{2}; a.m(b); A c{3}; B d{7}; d.s(); B::In in; printf("%d %d %d %d %d %d %d %d %d %d\n", a.v, b.v, a.k(), a.e(b), c.f(), c.g(), c.h(), use(d), in.z(d), peek(mka()) + peek2(mka())); return 0; }
