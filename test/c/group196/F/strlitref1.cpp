// a string literal under an auto reference keeps its array ([dcl.type.auto.deduct]/4) (1.6.214)
extern "C" int printf(const char *, ...);
const auto &gt = "abcd"; auto &gu = L"xy"; struct S { static inline const auto &m = "pqr"; }; template <class T> int len(T &&) { return sizeof(T); } template <class T, int N> int n(T (&)[N]) { return N; }
int main() { const auto &t = "abc"; auto &u = "de"; auto &&v = "fghi"; auto w = "zz"; static auto &sv = "statics"; const auto *p = "q"; printf("%d %d %d %d %d %s\n", (int) sizeof t, (int) sizeof u, (int) sizeof v, (int) sizeof w, (int) sizeof sv, p);
  printf("%d %d %d %d\n", (int) sizeof gt, (int) (sizeof gu / sizeof *gu), (int) sizeof S::m, n(t)); printf("%s %s %s %c %c\n", t, u, v, gt[2], S::m[1]); for (auto c : t) printf("%d ", c); const char (&x)[4] = t; printf("%d %d\n", x[1], len(v)); auto f = [&r = "mno"] { return sizeof r; }; printf("%d\n", (int) f()); }
