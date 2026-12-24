// hidden friends found through an argument's class: a derived class's object, a pointer, an array, a call's value, a nested
// class and enumeration, a pointer to a function, in a template and in a lambda whose result is the friend's, beside members of
// the name (1.6.196)
extern "C" int printf(const char *, ...);
#include <utility>
struct A { int k; A(int x) : k(x) {} friend int one(const A &a) { return a.k; } friend int pt(const A *a, int n) { return a->k * n; } friend int ar(A *a) { return a[1].k; } struct In { int q; }; friend int in(const In &i) { return i.q; } enum Co { red = 3 }; friend int en(Co c) { return c; }
   friend void swap(A &a, A &b) { using std::swap; swap(a.k, b.k); } friend int br(const A &a, int n) { return a.k + n; } friend int fp(int (*f)(A), int n) { return f(A(n)); } };
struct D : A { D(int x) : A(x) {} };
struct Holder { int one(int x) { return x + 1000; } int go() { return one(5); } int (*pt)(int, int); int go2() { return pt(6, 7); } };
template <class T> struct Box { T v; friend int cnt(const Box &) { return sizeof(T); } }; template <class T> struct Wrap { T w; };
template <class T> int both(const T &t) { return one(t); }
A mk(int n) { return A(n); } A arr[2] = {A(1), A(42)}; int neg(A a) { return -a.k; }
auto ded(const A &q) { return one(q) + 1; }
int main() { A a(7), b(8); D d(9); A *p = &a; Holder h; h.pt = [](int x, int y) { return x * y; }; swap(a, b); Wrap<A> w{A(3)};
    printf("%d %d %d %d %d %d\n", one(a), one(d), one(mk(3)), one(*p), pt(p, 2), ar(arr));
    printf("%d %d %d %d %d\n", h.go(), h.go2(), in(A::In{4}), en(A::red), br(A{4}, 5) );
    printf("%d %d %d %d\n", both(a), fp(neg, 5), cnt(Box<char>{'a'}), one(A(6)) + one(w.w));
    auto l = [&] { return one(a) + one(d); }; auto l3 = [](const A &q) { return one(q); }; decltype(one(a)) z = ded(a); printf("%d %d %d\n", l(), l3(a), z); }
