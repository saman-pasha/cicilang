// function, class and alias templates over an instance in namespaces, used in them and out of them; a member function that nothing uses is not made (1.6.214)
#include <vector.pl>
#include <string.pl>
extern "C" int printf(const char *, ...);
namespace a { struct pt { int x, y; }; static int bias = 1; template <class T> T first(const vector<T> &v) { return v[0]; } template <class T> int sum(const vector<T> &v) { int s = bias; for (const T &x : v) s += (int)x; return s; }
 namespace b { template <class T> struct box { vector<T> v; box() {} void put(const T &x); int n() const { return (int)len(v); } T last() const { return v[len(v) - 1]; } }; template <class T> void box<T>::put(const T &x) { push(v, x); }
  template <class T> int both(const vector<T> &v) { return sum(v) + (int)first(v); } template <class T> using list = vector<T>; int use() { box<int> q; q.put(3); vector<int> w = [int; 1, 2]; return q.n() + both(w); } }
 int mine() { b::box<double> d; d.put(1.5); vector<pt> ps; pt p = { 3, 4 }; push(ps, p); return d.n() + first(ps).y; } }
namespace c { int other() { vector<double> d = [double; 1.5, 2.5]; a::b::box<int> z; z.put(9); return a::sum(d) + z.last() + (int)a::first<double>(d); } }
int nn1(); int hh1(); int main() { nn1(); hh1(); vector<int> v = [int; 4, 5]; a::b::box<int> x; x.put(6); x.put(7); a::b::box<string> s; push(s.v, string("ab")); printf("%d %d %d %d %d %d\n", a::sum(v), a::first(v), a::b::both(v), a::b::use(), a::mine(), c::other()); printf("%d %d %d\n", x.n(), x.last(), s.n()); a::b::list<int> l; push(l, 1); printf("%d\n", (int)len(l)); { using namespace a; using namespace a::b; box<double> y; y.put(2.5); printf("%g %d\n", y.last(), sum(v)); } return 0; }
namespace ap_ { namespace detail { struct H { vector<int> v; int k; }; template <class T> struct box { vector<T> v; int n() const { return (int)len(v); } }; } template <class T> int cnt(const vector<T> &v) { return (int)len(v); } }
namespace ad = ap_::detail;
int nn1() { ad::H h; push(h.v, 3); vector<int> w = [int; 1, 2]; namespace a2 = ap_; printf("%d %d\n", (int)len(h.v), a2::cnt(w)); ad::box<int> b; push(b.v, 1); printf("%d\n", b.n()); return 0; }
namespace ha { int bias = 1; struct P { int k; }; template <class T> int sum(const vector<T> &v) { int s = bias; for (const T &x : v) s += (int)x; return s; } template <class T> struct box { vector<T> v; P p; int n() const { return (int)len(v) + p.k; } }; }
namespace hc { int bias = 100; struct P { double z; }; int other() { vector<double> d = [double; 1.5, 2.5]; ha::box<double> b; b.p.k = 4; return ha::sum(d) + b.n(); } }
int hh1() { vector<double> e = [double; 4.5]; ha::box<double> q; q.p.k = 2; printf("%d %d %d\n", hc::other(), ha::sum(e), q.n()); return 0; }
