// 1.6.214: the empty bases' own items of a braced list, at file scope, in a member and in an array
extern "C" int printf(const char *, ...);
struct L0 { }; struct E2 { }; struct L1 { int w; };
struct Im : L0, L1 { }; struct I2 : L0, E2, L1 { int f() const { return w; } };
struct M { Im i; int k; }; struct N { Im i; int k; int h() const { return k; } };
struct Iz : L0 { int z; }; struct In : L0, L1 { int q; };
Im g{{}, {1}}; I2 g2{{}, {}, {2}}; M gm{{{}, {3}}, 4}; N gn{{{}, {5}}, 6}; Im ga[2] = {{{}, {7}}, {{}, {8}}}; Iz gz{{}, 9}; In gi{{}, {10}, 11};
static M sm{{}, 12}; static Im si{{}, {15}};
int main() {
  Im l{{}, {1}}; I2 l2{{}, {}, {2}}; M lm{{{}, {3}}, 4}; N ln{{{}, {5}}, 6}; Im la[2] = {{{}, {7}}, {{}, {8}}}; Iz lz{{}, 9}; In li{{}, {10}, 11};
  static N st{{{}, {13}}, 14}; static Im sj{{}, {16}};
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", g.w, g2.f(), gm.i.w, gm.k, gn.i.w, gn.h(), ga[0].w, ga[1].w, gz.z, gi.w, gi.q);
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", l.w, l2.f(), lm.i.w, lm.k, ln.i.w, ln.h(), la[0].w, la[1].w, lz.z, li.w, li.q);
  printf("%d %d %d %d %d %d\n", sm.i.w, sm.k, st.i.w, st.k, si.w, sj.w);
}
