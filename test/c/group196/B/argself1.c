#include <stdio.h>
#define ID(x) x
#define PAR(x) (x)
#define TWO(x) ID(x)
#define PF(...) printf(__VA_ARGS__)
int main(void) {
  char p = ID(ID(300));
  char q = ID(PAR(300));
  char r = PAR(ID(300));
  char s = TWO(300);
  char t = TWO(ID(300));
  char u = PAR(PAR(PAR(300)));
  printf(ID(ID("%s\n")), 1);
  PF("%s\n", ID(ID(1)));
  PF(ID("%s\n"), PAR(1));
  return 0;
}
