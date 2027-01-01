// a declaration as a statement's part that a type's name begins (1.6.214)
extern "C" int printf(const char *, ...);
typedef int T; namespace n { struct Q { int a; struct R { int b; }; }; typedef long L; }
template <class U> struct V { U v; V(U a) : v(a) {} ~V() { printf("~V%d ", (int)v); } };
struct S { int a; ~S() { printf("~S%d ", a); } };
template <class U> int tg(U p) { int r = 0; if (p) U x = p; else U y; for (int i = 0; i < 2; i++) V<U> v(i + 4); do U z = r++; while (r < 3); return r; }
int f(int p) {
  int r = 0, q = 2;
  if (p) S s{p}; else S s{9};
  if (p) S(t){1};
  for (int i = 0; i < 2; i++) n::Q::R x = {r += i};
  while (r < 5) n::L k = r++;
  if (p) decltype(p) d = p, *e = &d;
  if (p) T *u = &r; if (p) const T c = 1; if (p) T a[2] = {1, 2}; if (p) T(w);
  if (p) auto x = p; if (p) T(*fp)(int) = f; if (p) ::T g = 3;
  if (p) r * q; if (p) (void)(q < r); if (p) S{3}; if (p) T(4); if (p) f(0); if (p) printf("p ");
  l: T x = 4; if (r == 7) goto l; return r + x; }
int main() { printf("%d\n", f(1)); printf("%d\n", f(0)); printf("%d\n", tg(1)); return 0; }
