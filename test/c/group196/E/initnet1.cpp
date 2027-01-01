extern "C" int printf(const char *, ...);
struct Tr { int k; static int d; Tr(int x) : k(x) { printf("+%d ", k); } Tr(const Tr &o) : k(o.k * 10) { printf("c%d ", k); } Tr(Tr &&o) : k(o.k + 1) { o.k = -1; printf("m%d ", k); } ~Tr() { printf("-%d ", k); ++d; } Tr &operator=(const Tr &o) { k = o.k; printf("=%d ", k); return *this; } }; int Tr::d;
struct Ag { int a; double b = 2.5; const char *s = "dflt"; int arr[3] = {7}; }; struct Ne { Ag g; Ag h[2]; int z; }; struct Emp {}; struct Wi { Emp e; int v; };
struct Mem { Tr a; Tr b{2}; Tr c = 3; Mem() : a(1) {} Mem(int x) : a(x), c(x + 1) {} };
struct Holder { const int ci; int &r; Tr &&rr; Holder(int &x) : ci(x), r(x), rr(static_cast<Tr &&>(g())) {} static Tr &g() { static Tr t(50); return t; } };
Tr mk(int x) { return Tr(x); } Tr mk2(bool b) { Tr a(1), c(2); return b ? a : c; } Tr nrvo(int x) { Tr t(x); t.k++; return t; } const Tr &pass(const Tr &t) { return t; }
struct Arr { int n; int p[4]{}; Arr(int k) : n(k) {} Arr(const Arr &) = delete; int &operator[](int i) { return p[i]; } int sum() const { int s = 0; for (int i = 0; i < n; i++) s += p[i]; return s; } };
union Un { int i; char c[4]; Un() : i(0x41424344) {} }; struct Lz { int v = init(); static int calls; static int init() { return ++calls * 5; } }; int Lz::calls;
int garr[] = {1, 2, 3, 4}; int g2[2][3] = {{1, 2}, {4}}; char msg[] = "hey"; const char *const names[] = {"a", "bb", "ccc"}; Ag gag{1, 3.5}; Ne gne = {{1}, {{2}, {3, 4.5, "x", {1, 2, 3}}}, 9}; double gd = garr[1] + 0.5;
int main() {
  { Tr a = mk(5); Tr b = mk2(true); Tr c = nrvo(7); const Tr &r = mk(8); Tr d = static_cast<Tr &&>(c); a = b; pass(Tr(9)); printf("| "); } printf("\n%d\n", Tr::d);
  { Mem m; printf("| "); Mem n(20); printf("| "); } printf("\n"); { int x = 4; Holder h(x); x = 6; printf("%d %d %d\n", h.ci, h.r, h.rr.k); }
  Ag a1{}, a2{.a = 4, .s = "des"}, a3 = {1, 2, "p", {1, 2, 3}}; printf("%d %g %s %d %d | %d %g %s | %d\n", a1.a, a1.b, a1.s, a1.arr[0], a1.arr[1], a2.a, a2.b, a2.s, a3.arr[2]); Wi w{{}, 5}; printf("%d\n", w.v);
  Arr ar(4); ar[1] = 5; ar[3] = 6; printf("%d\n", ar.sum()); Un u; printf("%c\n", u.c[0]); Lz l1, l2, l3{100}; printf("%d %d %d %d\n", l1.v, l2.v, l3.v, Lz::calls);
  printf("%d %d %d %s %g %s %d %g\n", (int) (sizeof garr / sizeof *garr), g2[1][0], g2[0][2], msg, gag.b, gne.h[1].s, gne.h[0].arr[0], gd); int vla[] = {[] { return 3; }(), garr[2]}; printf("%d\n", vla[0] + vla[1] + (int) sizeof names);
  Tr *ps[2] = {nullptr, nullptr}; { Tr arr[3] = {1, Tr(2), mk(3)}; printf("| "); } printf("\n"); int i{3}, j = {4}, k(5); printf("%d %d\n", i + j + k, ps[0] == ps[1]);
}
