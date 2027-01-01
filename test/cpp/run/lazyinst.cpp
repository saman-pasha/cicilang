// a class template's instance that only a pointer or a reference names is not made ([temp.inst]/2): a body that its
// arguments do not fit is no fault of a program that asks no complete type (1.6.172)
#include <cstdio>
template <int N> struct A { int v[N]; };
A<-1> *p;
template <class T> struct Inc { typename T::type x; };
struct H { Inc<long> *n; int k; };
Inc<int> *gp;
int take(Inc<char> *q, Inc<short> *r) { return q == nullptr && r == nullptr; }
void takeref(Inc<short> &r);
extern Inc<char> &gr;
struct HR { Inc<unsigned> &r; Inc<bool> &&rr; };
int count(Inc<bool> &&);
template <class T> struct Wrap { T t; };
struct Later;
Wrap<Later> *wl;
struct Later { int q; };
int get(Wrap<Later> *w) { return w->t.q; }
int main() {
  H h; h.n = nullptr; h.k = 3; p = nullptr; gp = nullptr;
  Wrap<Later> w; w.t.q = 9; wl = nullptr;
  std::printf("%d %d %d %d %d\n", h.k, p == nullptr, gp == nullptr, get(&w) + (wl == nullptr), take(nullptr, nullptr));
  return 0;
}
