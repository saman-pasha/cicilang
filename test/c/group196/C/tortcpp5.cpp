extern "C" int printf(const char *, ...);
struct Err { int code; const char *w; Err(int c, const char *s) : code(c), w(s) {} virtual ~Err() {} virtual int v() const { return code; } }; struct Big : Err { Big() : Err(9, "big") {} int v() const override { return code * 10; } };
struct Tr { const char *n; Tr(const char *s) : n(s) { printf("+%s ", n); } ~Tr() { printf("-%s ", n); } };
int f(int k) { Tr t("f"); if (k == 1) throw 5; if (k == 2) throw Big(); if (k == 3) throw Err(3, "three"); if (k == 4) throw "txt"; return k; }
int g(int k) { try { Tr t("g"); return f(k); } catch (int i) { printf("int%d ", i); throw; } catch (const Err &e) { printf("%s%d ", e.w, e.v()); if (k == 2) throw Err(e.code + 1, "again"); return -e.v(); } }
struct Mem { Tr a, b; Mem(int k) try : a("a"), b(k ? (throw 7, "b") : "b") { printf("body "); } catch (int i) { printf("ctor%d ", i); throw i + 1; } };
int noexc() noexcept { return 1; } int may() { return 2; } static_assert(noexcept(noexc()) && !noexcept(may()));
struct Guard { int &r; ~Guard() { ++r; } }; int finals(int &c) { Guard g{ c }; return c; }
union U { int i; float f; unsigned char c[4]; }; struct Bits { unsigned a : 3; signed b : 4; bool c : 1; unsigned : 0; int d : 20; };
struct Rng { struct It { int v; int operator*() const { return v; } It &operator++() { v += 2; return *this; } bool operator!=(It o) const { return v < o.v; } }; int n; It begin() const { return { 0 }; } It end() const { return { n }; } };
struct P3 { int x; double y; const char *z; }; P3 mk() { return { 1, 2.5, "z" }; } inline int gi = 4; namespace a::b { int deep = 11; } namespace ab = a::b;
enum class E : char { A = 'a', B }; using enum_t = E; constexpr int cx(int n) { int r = 0; for (int i = 0; i < n; i++) { if (i == 3) continue; r += i; } return r; } static_assert(cx(6) == 12);
[[nodiscard]] int nd() { return 3; } int dflt(int a, int b = gi, int c = cx(4)) { return a * 100 + b * 10 + c; }
int main() {
  for (int k = 0; k < 5; k++) { try { printf("%d ", g(k)); } catch (int i) { printf("m%d ", i); } catch (Err &e) { printf("E%d ", e.v()); } catch (...) { printf("any "); } printf("\n"); }
  try { Mem m(0); printf("ok "); } catch (...) {} try { Mem m(1); } catch (int i) { printf("got%d\n", i); } int c = 5; int r = finals(c); printf("%d %d\n", r, c);
  U u; u.f = 1.0f; printf("%x %d\n", u.i, u.c[3]); Bits b = { 9, -3, true, -77 }; printf("%u %d %d %d %zu\n", b.a, b.b, b.c, b.d, sizeof b);
  int s = 0; for (int x : Rng{ 7 }) s += x; auto [x, y, z] = mk(); printf("%d %d %g %s\n", s, x, y, z); if (int t = nd(); t > 2) printf("%d %d %d\n", t, ab::deep, dflt(1));
  switch (E e = E::B; e) { case E::A: printf("A\n"); break; case E::B: printf("B\n"); [[fallthrough]]; default: printf("d\n"); }
  int arr[]{ 1, 2, 3 }; auto &[p, q, w] = arr; p = q + w; printf("%d %d\n", arr[0], [&] { int k = 0; while (true) { if (++k > 4) break; } do { --k; } while (k > 2); return k; }()); goto end; end: return 0; }
