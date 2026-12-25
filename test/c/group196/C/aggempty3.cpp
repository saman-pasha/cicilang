// 1.6.214: ... in a run-time global, a return, an argument, a temporary, a member's initializer, an assignment and a new-expression
extern "C" int printf(const char *, ...);
int one() { return 1; }
struct Ct { int v; Ct(int x) : v(x) {} ~Ct() {} };
struct L0 { }; struct L1 { int w; }; struct Im : L0, L1 { }; struct Kn : L0, L1 { Ct c; }; struct Nn { Im i; Ct c; int k; }; struct Mm { Im i; int k; int m() const { return k; } };
Kn g1{{}, {5}, 6}; Nn g2{{{}, {7}}, 8, 9}; Im g3{{}, {one()}}; Mm g4{{{}, {one() + 1}}, 3}; Im g5[2] = {{{}, {one()}}, {{}, {4}}}; Nn g6[1] = {{{{}, {7}}, 8, 9}};
void show(Kn a, Nn b, Mm c, Im d) { printf("%d %d %d %d %d %d %d %d\n", a.w, a.c.v, b.i.w, b.c.v, b.k, c.i.w, c.k, d.w); }
Mm mk(int x) { return {{{}, {x}}, 3}; } Nn mn(int x) { return {{{}, {x}}, 8, 9}; } Im mi(int x) { return {{}, {x}}; } Kn mw(int x) { return {{}, {x}, 6}; } Mm mt(int x) { return Mm{{{}, {x}}, 3}; }
struct H { Mm m{{{}, {4}}, 5}; Nn n; H() : n{{{}, {6}}, 7, 8} {} };
int main() { Kn a{{}, {5}, 6}; Nn b{{{}, {7}}, 8, 9}; Im c{{}, {one()}}; Mm d{{{}, {one() + 1}}, 3}; Im e[2] = {{{}, {one()}}, {{}, {4}}}; Nn f[1] = {{{{}, {7}}, 8, 9}};
  show(g1, g2, g4, g3); show(a, b, d, c); printf("%d %d %d %d\n", g5[1].w, g6[0].i.w, e[1].w, f[0].i.w); show({{}, {5}, 6}, {{{}, {7}}, 8, 9}, {{{}, {1}}, 2}, {{}, {3}}); show(mw(1), mn(2), mk(3), mi(4)); show(Kn{{}, {5}, 6}, Nn{{{}, {7}}, 8, 9}, Mm{{{}, {1}}, 2}, Im{{}, {3}}); H h; printf("%d %d %d %d %d %d\n", h.m.i.w, h.m.k, h.n.i.w, h.n.c.v, h.n.k, mt(8).i.w);
  Mm *p = new Mm{{{}, {4}}, 5}; Nn *q = new Nn{{{}, {4}}, 5, 6}; d = {{{}, {9}}, 10}; d = Mm{{{}, {9}}, 11}; printf("%d %d %d %d %d\n", p->i.w, p->k, q->i.w, d.i.w, d.k); delete p; delete q; }
