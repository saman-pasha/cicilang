#include <cstdio>
namespace ns {
template <class T, class A, int K> struct Buf { T v[K]; int cap() const { return K; } };
template <class T> class Vec { template <class U, class A> using Buf = ns::Buf<U, A, 3>;
public: Buf<T, int> b; int cap() const { return b.cap(); } static int size() { return sizeof(Buf<T, int>); } };
}
template <class T, class V> struct Pt { T t; V v; };
struct Q { template <class A> struct Pt { A a; }; Pt<int> p; ::Pt<char, int> q; int f() { Pt<long> z = { 5 }; return (int)z.a + p.a + q.v; } };
struct L { template <class E> struct N { E e; }; template <class E> struct M { E e; M(E x) : e(x) {} }; };
L::N<char> g1{'q'}; L::N<int> g2 = {3};
int main() {
  ns::Vec<long> v; Q q = { { 1 }, { 'a', 2 } }; L::N<char> c{'r'}; L::N<int> d = {4}; L::M<int> m{6}; L::N<int> e{d};
  std::printf("%d %d %d\n", v.cap(), ns::Vec<char>::size(), q.f());
  std::printf("%c %d %c %d %d %d\n", g1.e, g2.e, c.e, d.e, m.e, e.e);
}
