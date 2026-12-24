#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
typedef struct bag { vector<int> v; int n; } bag;
static vector<int> make(int n) { vector<int> r; for (int i = 0; i < n; i++) push(r, i); return r; }
static bag mb(void) { bag b = { make(3), 7 }; return b; }
static void take(vector<int> v) { printf("%zu\n", len(v)); }
typedef struct big { bag b; int k; } big;
static big mg(void) { big g = { mb(), 9 }; return g; }
static vector<int> out(void) { return mg().b.v; }
int main(void) { vector<int> v = mg().b.v; printf("%zu %d\n", len(v), mg().b.v[1]); bag b = mg().b; printf("%zu %zu %d\n", len(b.v), sizeof(mg().b.v), mg().b.n); take(mg().b.v); v = mb().v; push(v, 4); printf("%zu %zu\n", len(v), len(out())); take(len(mb().v) ? mb().v : make(1)); for (int i = 0; i < mb().n - 5; i++) printf("%d ", i); printf("%zu\n", len(mb().v)); return 0; }
