#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
typedef struct bag { vector<int> v; int n; } bag;
static vector<int> make(int n) { vector<int> r; for (int i = 0; i < n; i++) push(r, i); return r; }
static bag mb(void) { bag b = { make(3), 7 }; return b; }
static void take(vector<int> v) { printf("%zu\n", len(v)); }
static size_t n = len(make(3)), k = mb().v.len; static vector<int> g = mb().v; static int z = mb().n;
int other(); int main(void) { printf("%zu %zu %zu %d\n", n, k, len(g), z); return other(); }
struct M { vector<int> a = mb().v; vector<int> b; int n = mb().n; int k; M() : b(mb().v), k(mb().n) {} };
int other() { M m; printf("%zu %zu %d %d\n", len(m.a), len(m.b), m.n, m.k); struct P { int q = mb().n; } p; printf("%d\n", p.q); return 0; }
