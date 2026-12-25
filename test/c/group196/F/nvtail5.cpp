extern "C" int printf(const char *, ...);
struct E {};
#define M(n) [[no_unique_address]] E n;
struct W { constexpr W(char k) : c(k) {} char c; M(a) M(b) M(d) }; struct Z : W { char m; constexpr Z(char k, char n) : W(k), m(n) {} }; struct Z2 { [[no_unique_address]] W w; char m; }; struct Z4 : W { char m; }; struct Q { int v; Z z; Z2 y[2]; Z4 x; };
constexpr Z gz{1, 2}; Z2 g2{W{3}, 4}; const Z2 g3[2] = {{W{5}, 6}, {{7}, 8}}; Z4 g4{{9}, 10}; Q gq{11, {12, 13}, {{{14}, 15}, {{16}, 17}}, {{18}, 19}}; static Z2 dyn = {W((char) printf("dyn\n")), 21};
struct N1 { constexpr N1(int k) : a(k), c(k + 1) {} int a; char c; }; struct K { [[no_unique_address]] N1 n; char m; bool b : 2; }; struct V { int v = 5; }; struct KV : virtual V { [[no_unique_address]] W w{33}; char m = 34; }; K gk{{1}, 2, 1}; KV gkv; struct KW : KV { char q = 35; }; KW gkw;
Z2 mk(int k) { return Z2{W((char) k), (char) (k + 1)}; } void set(W &w) { w = W(50); }
int main() { printf("%d %d %d %d %d %d %d %d %d %d\n", gz.c, gz.m, g2.w.c, g2.m, g3[0].w.c, g3[0].m, g3[1].w.c, g3[1].m, g4.c, g4.m); printf("%d %d %d %d %d %d %d %d %d %d\n", gq.v, gq.z.c, gq.z.m, gq.y[0].w.c, gq.y[0].m, gq.y[1].w.c, gq.y[1].m, gq.x.c, gq.x.m, dyn.m);
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", gk.n.a, gk.n.c, gk.m, gk.b, gkv.v, gkv.w.c, gkv.m, gkw.w.c, gkw.m, gkw.q, gkw.v); Z2 l = mk(40); set(l.w); printf("%d %d\n", l.w.c, l.m); Z z = gz; z.W::operator=(W(60)); printf("%d %d\n", z.c, z.m); Z4 a4[2] = {{{1}, 2}, g4}; a4[0] = a4[1]; static_cast<W &>(a4[0]) = W(70); printf("%d %d\n", a4[0].c, a4[0].m); Q q = gq; q.z = Z(80, 81); q.y[0].w = W(82); printf("%d %d %d %d\n", q.z.c, q.z.m, q.y[0].w.c, q.y[0].m); printf("%zu %zu %zu\n", sizeof(Q), sizeof(KV), sizeof(KW)); return 0; }
