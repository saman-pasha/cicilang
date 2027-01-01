/* a statement's words among the preprocessor's inside it, and a typedef of no name before a directive (1.6.196) */
int f(int a, int b, int c) { return a + b + c; }
int g(unsigned u) {
  char c = f(1.5, 2, 3) +
#warning a
   300;
  c = f(f(2.5, 1,
#warning b
   1), 3.5, 1) + (u < 0) +
#warning c
   4.5;
  if (c == 300 &&
#warning d
   u >= 0) c = 1;
  int x = 1.5
#warning e
   , y = 2.5;
  x == y
#warning f
   ;
  return 2.5 +
#warning g
   1.5;
}
int h(int n) {
  char c = (char)n +
#warning h
   300;
  while (n +
#warning i
    f(1.5, 2, 3))
    n--;
  if (f(1.5, 2,
#warning j
    3)) { c = 300; }
#warning k
  switch (n)
#warning l
  { case 1: return 2.5; }
  return c;
}
typedef struct S { int a; };
#warning first
typedef int;
#define A 1
#define A 2
int main(void) { return 0; }
