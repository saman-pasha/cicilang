// an owner handed to a template's `T *': T is the type with no word of its own
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct rec { own char *name; int k; };
template <class T> T pick(T *p, int i) noexcept { return p[i]; }
template <class T> T *step(T *p, int i) noexcept tie p { return p + i; }
template <class T> const T *last(const T *p, int n) noexcept tie p { return p + n - 1; }
template <class T> void fill(T *p, int n, T v) noexcept { for (int i = 0; i < n; i++) p[i] = v; }
template <class T> void swap2(T *a, T *b) noexcept { T t = *a; *a = *b; *b = t; }
template <class T> int count(T *p, int n) noexcept { int c = 0; for (T *q = p; q != p + n; q++) c += q->k; return c; }
template <class T, int N> int total(T (&a)[N]) noexcept { int s = 0; for (int i = 0; i < N; i++) s += a[i]; return s; }
struct vec { own int *v; int n; template <class U> int at(U *p) const noexcept { return (int)(p - v); } };
int main() {
  own int *v = (int *)calloc(4, sizeof(int)); own rec *r = (rec *)calloc(2, sizeof(rec)); own char *s = strdup("abc"); if (!v || !r || !s) { free(v); free(r); free(s); return 1; }
  fill(v, 4, 7); v[1] = 3; swap2(v, v + 1); int *q = step(v, 1); const int *l = last(v, 4); printf("%d %d %d %d\n", pick(v, 0), pick(v, 1), *q, *l);
  r[0].k = 2; r[1].k = 5; printf("%d %c\n", count(r, 2), pick(s, 1)); int a[3] = {1, 2, 3}; printf("%d %d\n", total(a), pick(a, 2));
  vec w = {(int *)calloc(3, sizeof(int)), 3}; if (w.v) { w.v[2] = 9; printf("%d %d %d\n", w.at(w.v + 2), pick(w.v, 2), *step(w.v, 2)); } free(w.v);
  free(v); free(r); free(s); return 0;
}
