// the bit-fields that a structured binding by reference names ([dcl.struct.bind]/5; 1.6.214)
extern "C" int printf(const char *, ...);
struct D { int a; int b : 3; unsigned c : 5; bool e : 1; }; struct K { int b : 4; int w; int f() const { return b; } }; D gd{4, 1, 2, false}; D &gr() { return gd; }
int main() { D d{1, -2, 31, true}; auto &[p, q, r, s] = d; q = 1; r--; s = false; p += 5; printf("%d %d %u %d\n", d.a, d.b, d.c, d.e); printf("%d %d %zu\n", q + 1, p + r, sizeof(+q)); auto [h, i, j, k] = d; i = 3; printf("%d %d\n", d.b, i);
  K ks[2] = {{1, 2}, {3, 4}}; for (auto &[b, w] : ks) { b++; w = b * 10; } printf("%d %d %d %d\n", ks[0].b, ks[0].w, ks[1].f(), ks[1].w); auto &&[x, y, z, u] = gr(); y = 3; { int y = 7; printf("%d %d\n", y, gd.b); } const auto &[l, m] = ks[0]; printf("%d %d\n", l, m); K kk{5, 6}; auto &[t, v] = kk; t = -3; v--; printf("%d %d\n", kk.f(), kk.w); }
