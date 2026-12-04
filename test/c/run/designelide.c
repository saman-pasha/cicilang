/* A C GLOBAL'S LIST ELIDED INTO ITS ELEMENTS' OR MEMBERS' BRACES BEFORE ITS FIRST DESIGNATOR (1.6.113; C17 6.7.9/17, /20): the items
   before the designator are braced first, so that the designator lands where the cursor reached, as a local's list and clang have it;
   an excess item past the bound ends the list before the designator. */
#include <stdio.h>
struct p { int a, b; };
struct q { struct p x; int c; };
struct p g1[2] = {1, 2, 3, 4, [0].a = 9};
struct p g2[2] = {1, 2, 3, 4, 5, [0].a = 9};
struct q g3 = {1, 2, 3, .x.b = 7};
int g4[2][2] = {1, 2, 3, 4, [1][0] = 8};
int main(void) {
  static struct p s1[2] = {1, 2, 3, 4, [1].b = 6};
  struct p l1[2] = {1, 2, 3, 4, [0].a = 9};
  printf("%d %d %d %d\n", g1[0].a, g1[0].b, g1[1].a, g1[1].b);
  printf("%d %d %d %d\n", g2[0].a, g2[0].b, g2[1].a, g2[1].b);
  printf("%d %d %d\n", g3.x.a, g3.x.b, g3.c);
  printf("%d %d %d %d\n", g4[0][0], g4[0][1], g4[1][0], g4[1][1]);
  printf("%d %d %d %d\n", s1[0].a, s1[0].b, s1[1].a, s1[1].b);
  printf("%d %d %d %d\n", l1[0].a, l1[0].b, l1[1].a, l1[1].b);
  return 0;
}
