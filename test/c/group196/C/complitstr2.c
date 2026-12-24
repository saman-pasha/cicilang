#include <stdio.h>
#include <string.h>
typedef char S[]; typedef const char CS[]; typedef __CHAR16_TYPE__ c16; typedef __CHAR32_TYPE__ c32;
struct H { char *p; int n; } h = { (char[]){"in a global"}, sizeof (char[]){"12345"} };
static char *tab[] = { (char[]){"one"}, (S){"two"}, (char[]){("three")} };
#define STR(x) ((char[]){x})
static void up(char *s) { for (; *s; s++) if (*s >= 'a' && *s <= 'z') *s -= 32; }
int main(void) {
  char *a = STR("macro"); up(a); puts(a); char *b = (S){"typedef"}; up(b); puts(b); puts((CS){"const"}); puts(h.p); printf("%d\n", h.n);
  for (int i = 0; i < 3; i++) { up(tab[i]); puts(tab[i]); }
  for (int i = 0; i < 2; i++) { char *q = (char[]){"loop"}; q[i] = '-'; puts(q); }
  c16 *w = (c16[]){u"ab"}; c32 *v = (c32[]){U"cde"}; printf("%d %d %d %zu %zu\n", w[1], w[2], v[2], sizeof((c16[]){u"ab"}), sizeof((c32[]){U"cde"}));
  char (*pa)[4] = &(char[]){"xyz"}; printf("%zu %s\n", sizeof *pa, *pa); printf("%zu\n", strlen((char[]){"a" "bc" "def"}));
  puts(&(char[]){"offset"}[3]); printf("%c\n", (char[]){"index"}[1]); return 0;
}
