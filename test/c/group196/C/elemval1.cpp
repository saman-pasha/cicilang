extern "C" int printf(const char *, ...);
struct I { int op; int arg = 7; }; struct S { int v; S(int v) : v(v * 2) {} S(const S &o) : v(o.v + 1) {} ~S() {} }; struct D : I { int z = 1; };
template <int N, class T> struct P { T code[N]; int n = 4; }; template <class T, class... J> P(T, J...) -> P<1 + sizeof...(J), T>;
P<1, I> g{I{3}}; P<3, I> h{I{1, 2}, I{5}}; constexpr P k{I{1, 5}, I{2}}; static_assert(k.code[0].arg == 5 && k.code[1].arg == 7);
int f(const P<2, I> &p) { return p.code[0].op * 10 + p.code[1].arg; }
int main() { P<1, S> p{S{4}}; P<2, S> *q = new P<2, S>{S{1}, S{2}}; printf("%d %d %d %d\n", p.code[0].v, p.n, q->code[0].v, q->code[1].v); delete q; printf("%d %d %d %d %d\n", g.code[0].op, g.code[0].arg, h.code[1].op, h.code[2].arg, h.n); D d{{8, 9}, 2}; I i = {6}; P<2, I> r{d, i}; printf("%d %d %d\n", f(r), f({I{4}}), f(P<2, I>{i})); }
