/* tables of many strings and records (1.6.196): each its own text, the first, the last, one written twice, wide ones among them, those
   of a function between those of the file, compound literals' and temporaries' names beside them */
#include <stdio.h>
#include <string.h>
#include <wchar.h>
#define T(p) p "0", p "1", p "2", p "3", p "4", p "5", p "6", p "7", p "8", p "9"
#define H(p) T(p "0"), T(p "1"), T(p "2"), T(p "3"), T(p "4"), T(p "5"), T(p "6"), T(p "7"), T(p "8"), T(p "9")
#define R(i) { i, "r" #i, i * 0.5, { #i, "z" } }
#define R5(i) R(i##0), R(i##1), R(i##2), R(i##3), R(i##4)
struct rec { int n; const char *s; double d; const char *two[2]; };
static const char *names[] = { H("a"), H("b"), H("c"), "a00", H("d") };
static struct rec recs[] = { R5(1), R5(2), R5(3), R5(4), R5(5), R5(6) };
const wchar_t *wide[] = { L"w0", L"w1", L"a00", L"w0" };
struct p { int x, y; };
static int sum(const struct p *q) { return q->x * q->y; }
static const char *pick(int i) {
  static const char *kept[] = { H("k"), "a00" };
  switch (i) { case 0: return "a00"; case 1: return "only here"; case 2: return kept[100]; default: return kept[i]; }
}
int main(void) {
  unsigned long h = 5381; size_t i;
  for (i = 0; i < sizeof names / sizeof names[0]; i++) for (const char *c = names[i]; *c; c++) h = h * 33 + (unsigned char)*c;
  for (i = 0; i < sizeof recs / sizeof recs[0]; i++) h = h * 31 + (unsigned long)recs[i].n + strlen(recs[i].s) + (unsigned long)(recs[i].d * 2) + (unsigned long)recs[i].two[0][0] + (unsigned long)recs[i].two[1][0];
  printf("%zu %zu %lx\n", sizeof names / sizeof names[0], sizeof recs / sizeof recs[0], h);
  printf("%s %s %s %s %s\n", names[0], names[299], names[300], names[301], names[400]);
  printf("%s %s %s %s\n", pick(0), pick(1), pick(2), pick(57));
  printf("%s %s %s\n", recs[0].s, recs[29].s, recs[29].two[0]);
  printf("%ls %ls %d\n", wide[1], wide[2], wcscmp(wide[0], wide[3]));
  printf("%d %d %d\n", sum(&(struct p){ 3, 4 }), sum(&(struct p){ 5, 6 }), sum((struct p[]){ { 7, 8 }, { 1, 1 } }));
  return 0;
}
