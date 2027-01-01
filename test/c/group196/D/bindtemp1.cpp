// a structured binding whose initializer makes a temporary with a destructor: its names outlive the statement
extern "C" int printf(const char *, ...);
struct S { int k; S(const char *s) : k(s[0]) { printf("+%c ", k); } S(const S &o) : k(o.k) { printf("=%c ", k); } ~S() { printf("-%c ", k); k = 0; } };
struct R { int a; bool b; }; template <class A, class B> struct pr { A first; B second; }; struct H { S s; int n; };
R ins(const S &s) { return {s.k, true}; } pr<int, bool> in2(const S &s) { return {s.k, true}; } H mk(const S &s, int n) { return {s, n}; } const H &same(const H &h, const S &) { return h; }
int arr[2] = {1, 2}; using A2 = int[2]; A2 &ar(const S &) { return arr; }
template <class T> int tp(T t) { auto [x, y] = in2(t); auto [p, q] = in2("t"); return x + p + y + q; }
int loop(int n) { int s = 0; for (int i = 0; i < n; i++) { auto [x, y] = in2(i ? "p" : "q"); if (i == 1) continue; s += x; } while (n--) { auto [x, y] = ins("w"); s += y; if (n == 1) break; } return s; }
int early(int c) { auto [x, y] = in2("e"); if (c) return x; auto &&[z, w] = in2("f"); return z + w; }
int main() { auto [it, ok] = ins("a"); auto [x, y] = in2("b"); printf("\n%d %d %d %d\n", it, ok, x, y); { auto [h, n] = mk("c", 3); printf("in %d %d ", h.k, n); } printf("\n");
  const H hh{"h", 4}; const auto &[hs, hn] = same(hh, "i"); auto &[a0, a1] = ar("j"); a1 = 7; printf("\n%d %d %d %d\n", hs.k, hn, a0, arr[1]); printf("\n%d\n", tp("k")); printf("%d\n", loop(3)); printf("%d %d\n", early(0), early(1));
  if (auto [u, v] = in2("m"); v) printf("%d\n", u); switch (auto [u, v] = in2("n"); (int) v) { case 1: printf("%d\n", u); } auto l = [&] { auto [u, v] = in2("l"); return u + v; }; printf("%d\n", l()); return 0; }
