extern "C" int printf(const char *, ...);
struct Out { template <class T> struct In { T n; int k; int h() const { return n * 10 + k; } }; struct P { int a, b; int s() const { return a + b; } }; typedef In<int> II; };
namespace n { template <class T> struct Q { T v; T g() const { return v; } }; struct R { template <int N> struct A { int x[N]; int sz() const { return N; } }; }; }
template <class T> int u() { typename T::II a{3, 4}; typename T::II b{a}; typename T::P p{5}; typename T::P q{p}; typename T::template In<char> c{'a'}; return a.h() + b.h() + p.s() + q.s() + c.h(); }
Out::In<int> g1{1, 2}; Out::In<int> g2{g1}; n::Q<int> g3{g1.h()}; Out::P g4[2] = {{1, 2}, {3}};
Out::In<int> mk(int i) { return {i, 1}; } int f(Out::In<int> x) { return x.h(); }
int main() { Out::In<int> a{1}; Out::In<int> b{a}; Out::In<int> c = {a}; Out::In<int> d{Out::In<int>{2, 3}}; n::Q<long> e{7}; n::Q<Out::P> s{{1, 2}}; n::Q<Out::P> s2{g4[1]}; n::R::A<3> r{1, 2, 3}; n::R::A<3> r2{r}; Out::In<int> arr[2] = {a, {5, 6}}; const Out::In<int> &ref{d};
  printf("%d %d %d %d %ld %d %d %d %d %d %d\n", a.h(), b.h(), c.h(), d.h(), e.g(), s.g().s(), s2.g().s(), r2.sz() + r2.x[2], arr[1].h(), ref.h(), u<Out>()); printf("%d %d %d %d %d\n", g2.h(), g3.g(), g4[1].s(), f({8, 9}), f(mk(4))); static Out::In<int> st{g1.h(), 1}; printf("%d\n", st.h()); return 0; }
