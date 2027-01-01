/* C23's opaque declaration of an enumeration of a fixed type is complete (1.6.196): its object was an int's */
#include <stdio.h>
enum fixed : long; enum fixed fx = 5000000000; enum small : unsigned char; struct S { enum small a, b; enum fixed c; } s = { 300 & 255, 2, 3 };
enum full : short; enum full early(enum full a) { return a; } enum full : short { FA = 7, FB }; enum full fu = FB;
enum full : short; enum small : unsigned char;
int main(void) {
  enum local : long; enum local l = 6000000000; enum fixed *p = &fx;
  printf("%d %d %d %d %d %d\n", (int)sizeof(fx), (int)sizeof(enum fixed), (int)sizeof(enum small), (int)sizeof(struct S), (int)sizeof(enum full), (int)sizeof(l));
  printf("%ld %d %d %ld %d %d %ld %ld\n", (long)fx, s.a, s.b, (long)s.c, fu, early(FA), (long)l, (long)*p);
  switch (fu) { case FB: break; }
  return 0;
}
