// hidden friends found through each kind of argument that has a class (1.6.196)
extern "C" int printf(const char *, ...);
#include <string>
#include <vector>
#include <memory>
struct A { int k; A(int x = 0) : k(x) {} friend int one(const A &a) { return a.k; } friend std::string to_string(const A &a) { return "A" + std::to_string(a.k); } friend A operator+(const A &a, const A &b) { return A(a.k + b.k); }
  A &operator++() { ++k; return *this; } A operator++(int) { A t = *this; ++k; return t; } A &me() { return *this; } int self() { return one(*this) + one(me()); } static A make(int n) { return A(n); } A operator()(int n) const { return A(k * n); } A operator[](int n) const { return A(k + n); } A operator-() const { return A(-k); } friend int pp(A *const *q) { return (*q)->k; } friend int rr(A (&x)[2]) { return x[0].k + x[1].k; } friend int mm(int A::*m, int n) { return n; } friend int vv(const std::vector<A> &v) { return (int)v.size(); } };
struct H { A a; A *p; A arr[3]; A get() const { return a; } }; struct Conv { operator A() const { return A(77); } };
template <class T> int gen(T t) { return one(t) + one(T(4)); }
template <class T> struct Q { T t; int go() { return one(t); } };
int main() {
    A a(1), b(2); H h; h.a = A(3); h.p = &b; h.arr[1] = A(5); A (*f)(int) = A::make; bool c = a.k == 1; std::unique_ptr<A> u(new A(6)); std::vector<A> v{A(7), A(8)}; auto l = [] { return A(9); }; A *pa = &a; A two[2] = {A(1), A(2)};
    printf("%d %d %d %d %d\n", one(c ? a : b), one((a, b)), one(a = A(10)), one(*new A(11)), one(h.arr[1]));
    printf("%d %d %d %d %d\n", one(h.a), one(*h.p), one(h.get()), one(static_cast<const A &>(a)), one((A)12));
    printf("%d %d %d %d %d\n", one(a + b), one(++a), one(a++), one(std::move(a)), one(f(13)));
    printf("%d %d %d %d %d\n", one(*u), one(v[1]), one(l()), one(a(2)), one(a[3]));
    printf("%d %d %d %d %d\n", one(-a), a.self(), gen(a), Q<A>{A(14)}.go(), pp(&pa));
    printf("%d %d %d %s\n", rr(two), mm(&A::k, 3), vv(v), to_string(a).c_str()); using std::to_string; printf("%s\n", to_string(5).c_str());
    printf("%d %d %d\n", one(A{15}), one(A()), one(({ A z(16); z; }))); for (auto &x : v) printf("%d ", one(x)); for (A x : v) printf("%d ", one(x)); printf("\n"); auto &[k] = a; (void)k; printf("%d\n", one(v.front())); }
