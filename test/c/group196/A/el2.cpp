#include <stdio.h>
struct node { char buf[4]; int v[2]; };
struct node n1 = { "abc", 1, 2 };
struct node n2[2] = { "abc", 1, 2, "de", 3, 4 };
struct node n3[2] = { { "abc", 1, 2 }, { "de", 3, 4 } };
int main(void) { static struct node s = { "xyz", 5, 6 }; struct node l = { "uvw", 7, 8 }; struct node m[2] = { "abc", 1, 2, "de", 3, 4 };
  printf("%s %d %s %d %s %d %s %d %s %d %s %d\n", n1.buf, n1.v[1], n2[1].buf, n2[1].v[0], n3[1].buf, n3[1].v[1], s.buf, s.v[1], l.buf, l.v[0], m[1].buf, m[1].v[1]); return 0; }
