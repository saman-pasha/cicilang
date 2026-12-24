extern "C" int printf(const char *, ...);
#include <memory>
#include <vector>
#include <optional>
class K { int v; K(int v) : v(v) {} friend struct Mk; friend K make(int); public: K() : v(0) {} K(double d, int k) : v((int)d + k) {} int get() const { return v; } static K of(int v) { return K(v); } K next() const { return v + 1; } static std::vector<K> many() { std::vector<K> r; r.push_back(K(3)); r.push_back(4); return r; } static std::unique_ptr<K> up(int n) { return std::unique_ptr<K>(new K(n)); } struct In { int z = 7; K g() { return 9; } }; };
struct Mk { K operator()(int n) const { K k(n); return k; } template <class T> K t(T n) { return K(n); } };
K make(int n) { return K(n * 2); }
class Base { protected: Base(int n) : n(n) {} public: int n; Base(const Base &) = default; }; struct Der : Base { Der() : Base(5) {} Der(int k) : Base(k) {} static Der *mk() { return new Der(6); } }; struct Der2 : Base { using Base::Base; Der2(char c) : Base(c) {} };
class Sing { int c = 0; Sing() {} Sing(const Sing &) = delete; public: static Sing &get() { static Sing s; return s; } int hit() { return ++c; } };
template <class T> class Tk { T v; explicit Tk(T v) : v(v) {} public: Tk() : v() {} static Tk of(T x) { return Tk(x); } template <class U> static Tk from(U u) { Tk t((T)u); return t; } T get() const { return v; } };
int main() {
  printf("%d %d %d %d %d\n", K::of(1).get(), K::of(1).next().get(), K::many()[1].get(), K::up(8)->get(), K(1.5, 2).get());
  K::In in; auto l = [] { return K::of(12); }; printf("%d %d %d %d %d %d\n", in.z, in.g().get(), Mk()(3).get(), Mk().t(4L).get(), make(5).get(), l().get());
  Der d; Der2 e('a'); Der *p = Der::mk(); printf("%d %d %d %d\n", d.n, e.n, p->n, Der(9).n); delete p; Sing::get().hit(); printf("%d\n", Sing::get().hit());
  printf("%d %d\n", Tk<int>::of(4).get(), Tk<int>::from(2.5).get()); std::optional<K> o = K::of(6); K c = *o; std::vector<K> v(2, c); printf("%d %d\n", c.get(), v[1].get());
}
