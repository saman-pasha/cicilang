/* A FOR'S STOPS IN CLANG'S ORDER (1.6.207): the second part goes up to its `;', and a name after a missing `;' has its word after it */
struct P { int a, b; };
int main(void) {
  struct P p;
  int x = 0;
  p = (struct P){1, 2} z;
  y = 1; x = 1 w;
  for (x = 0; x < 3 v; x++) x += 0;
  for (x = 0; x < 3 4; x++) ;
  return p.a + x;
}
