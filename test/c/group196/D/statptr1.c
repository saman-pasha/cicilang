#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { int k; const char *name; struct ent *sub; }; static struct ent sub[] = { { 7, "seven", 0 } }; static struct ent tab[] = { { 1, "one", 0 }, { 2, "two", sub }, { 0, 0, 0 } };
const struct ent *look(int k) { const struct ent *p = tab; while (p->k) { if (p->k == k) return p; ++p; } return k == 9 ? &tab[0] : NULL; }
const char *nameof(int k) { const char *r = "none"; int i; for (i = 0; tab[i].k; i++) if (tab[i].k == k) r = k == 1 ? "uno" : "dos"; return r; }
struct ent *mid(int k) { struct ent *lo = tab, *hi = tab + 2, *m; while (lo < hi) { m = lo + (hi - lo) / 2; if (m->k < k) lo = m + 1; else hi = m; } return lo; }
int *slot(int i) { static int a[4]; int *p = a; p += i; return &p[0]; }
char *skip(char *s) { while (*s == ' ') s++; return s; }
int main(void) { 
  const struct ent *e = look(2); if (e) printf("%s %s\n", e->name, e->sub->name); printf("%s %s %d %d\n", nameof(1), nameof(5), look(9)->k, look(4) == NULL); printf("%s\n", mid(2)->name); struct ent *m = mid(1); m->k = 5; printf("%d\n", tab[0].k); *slot(2) = 5; int *q = slot(2); printf("%d\n", *q); return 0; }
