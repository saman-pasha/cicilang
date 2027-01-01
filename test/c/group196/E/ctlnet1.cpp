extern "C" int printf(const char *, ...);
struct Err { int code; Err(int c) : code(c) {} virtual ~Err() {} virtual const char *what() const { return "err"; } }; struct IoErr : Err { IoErr(int c) : Err(c * 10) {} const char *what() const override { return "io"; } }; struct Plain { int a, b; };
struct G { const char *n; G(const char *s) : n(s) { printf("[%s ", n); } ~G() { printf("%s] ", n); } }; int depth(int n) { G g("d"); if (n == 0) throw IoErr(3); return depth(n - 1) + 1; }
struct Thrower { G a; int v; Thrower(bool t) : a("a"), v(t ? throw 5 : 6) {} }; struct Mb { G g{"m"}; Mb() try : x(f()) { } catch (int e) { printf("ctor %d ", e); } int f() { throw 8; } int x; };
int noex(int x) noexcept { return x; } int maybe(int x) noexcept(false) { if (x > 2) throw x; return x; } template <class F> int guard(F f) { try { return f(); } catch (const Err &e) { return e.code; } catch (int i) { return i + 1000; } catch (const char *s) { return s[0]; } catch (Plain &p) { return p.a * p.b; } catch (...) { return -1; } }
int sw(int x) { switch (x) { case 1: case 2: return 12; case 3: { int y = x * 2; return y; } case 4: x++; [[fallthrough]]; case 5: x += 10; break; default: return -x; } return x; }
int loops() { int s = 0; for (int i = 0, j = 10; i < j; ++i, --j) { if (i == 2) continue; s += i * j; if (s > 50) break; } int k = 0; do { k++; if (k == 3) continue; s++; } while (k < 5); while (true) { if (++s % 7 == 0) break; } outer: for (int a = 0; a < 3; a++) for (int b = 0; b < 3; b++) { if (a * b == 2) goto done; s++; } done: return s; }
int fin(int x) { G g("f"); try { G h("t"); if (x == 1) return 1; if (x == 2) throw 2; } catch (int) { G c("c"); return 22; } return 3; }
struct Range { int lo, hi; struct It { int v; int operator*() const { return v; } It &operator++() { ++v; return *this; } bool operator!=(It o) const { return v != o.v; } }; It begin() const { return {lo}; } It end() const { return {hi}; } }; Range mkr(int n) { return {0, n}; }
int main() {
  try { depth(2); } catch (Err &e) { printf("%s %d\n", e.what(), e.code); } try { Thrower t(true); } catch (int i) { printf("%d\n", i); } try { Mb m; } catch (int i) { printf("again %d\n", i); }
  printf("%d %d %d %d %d %d\n", guard([] { return 1; }), guard([]() -> int { throw IoErr(4); }), guard([]() -> int { throw 7; }), guard([]() -> int { throw "z"; }), guard([]() -> int { throw Plain{6, 7}; }), guard([]() -> int { throw 1.5; }));
  try { try { throw IoErr(1); } catch (Err &e) { e.code++; throw; } } catch (IoErr &e) { printf("%d\n", e.code); } try { try { throw 1; } catch (int) { throw 2L; } } catch (long l) { printf("%ld\n", l); } printf("%d %d\n", noexcept(noex(1)), noexcept(maybe(1)));
  for (int i = 0; i < 7; i++) printf("%d ", sw(i)); printf("\n%d\n", loops()); int a = fin(1); int b = fin(2); int c = fin(3); printf("%d %d %d\n", a, b, c);
  int s = 0; for (int x : mkr(5)) s += x; for (auto r = mkr(3); int x : r) s += x; int arr[2][2] = {{1, 2}, {3, 4}}; for (auto &row : arr) for (int &x : row) x *= 2; for (const auto &row : arr) for (int x : row) s += x; printf("%d\n", s);
  if (int n = sw(3); n > 5) printf("if %d\n", n); else printf("else %d\n", n); switch (int q = sw(1); q) { case 12: printf("q\n"); } while (int m = s % 5) { s++; if (m == 4) break; } printf("%d\n", s); int t = s > 3 ? s < 100 ? 1 : 2 : 3; bool f = !t || (t & 1) == 1 && t != 2; printf("%d %d %d\n", t, f, (s, t, 9));
}
