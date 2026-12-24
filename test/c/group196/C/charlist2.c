/* cicilang 1.6.214: their bounds and their values */
#include <stdio.h>
#include <wchar.h>
wchar_t w[] = {L"ab", 1};
unsigned char u[] = {"xyz", 'q', 300};
struct R { char n[6]; short v[2]; } r[] = { {{"abc", 5}, {1, 2}}, {{"de"}, {3}} };
char *names[] = {"a", "b"};
int main(void) {
  char l[] = {"local", 0}; wchar_t lw[] = {L"q", 2, 3}; struct R lr = { {"zz", 9}, {7} };
  static char s[] = {"stat", 1}; char *cl = (char[]){"lit", 8};
  printf("%zu %zu %zu %zu %zu %s %s %s %s %d %s %s\n", sizeof w / sizeof *w, sizeof u, sizeof l, sizeof lw / sizeof *lw, sizeof s, r[0].n, r[1].n, l, lr.n, lr.v[0], cl, names[1]);
  return 0;
}
