// the own fields of the elements that a pointer reaches, in C++: by an index, a reference, a walking pointer, in a class, moved whole, deleted
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int n; }; struct P { own int *p; };
static int a1() { own S *v = (own S *)calloc(2, sizeof(S)); if (!v) return 1; v[1].a = strdup("x"); puts(v[1].a); free(v[1].a); free(v); return 0; }
class Tab { own S *v; int n; public: Tab() : v((own S *)calloc(3, sizeof(S))), n(3) {} ~Tab() { for (int i = 0; i < n; i++) free(v[i].a); free(v); } void set(int i, const char *s) { free(v[i].a); v[i].a = strdup(s); } void show() const { for (int i = 0; i < n; i++) if (v[i].a) puts(v[i].a); } Tab(const Tab &) = delete; Tab &operator=(const Tab &) = delete; };
static int a3() { Tab t; t.set(0, "a"); t.set(2, "c"); t.set(0, "b"); t.show(); return 0; }
static int a4() { own P *v = new P[2]{}; defer(v) { for (int i = 0; i < 2; i++) delete v[i].p; delete[] v; } v[0].p = new int(4); v[1].p = new int(5); printf("%d\n", *v[0].p + *v[1].p); return 0; }
static int a5() { own S *v = (own S *)calloc(2, sizeof(S)); if (!v) return 1; v[1].a = strdup("x"); S &r = v[1]; puts(r.a); free(r.a); r.a = nullptr; free(v); return 0; }
static int a6() { own S *v = (own S *)calloc(2, sizeof(S)); if (!v) return 1; v[1].a = strdup("x"); for (S *s = v; s != v + 2; ++s) { free(s->a); s->a = nullptr; } free(v); return 0; }
static int a9() { own P *v = new P[2]{}; defer(v) { for (int i = 0; i < 2; i++) delete v[i].p; delete[] v; } v[0].p = new int(4); delete v[0].p; delete v[0].p; return 0; }
static int b2() { own S *v = (own S *)calloc(2, sizeof(S)); if (!v) return 1; v[1].a = strdup("x"); S t = move(v[1]); puts(t.a); free(v[1].a); free(t.a); free(v); return 0; }
int main() { return a1() | a3() | a4() | a5() | a6() | a9() | b2(); }
