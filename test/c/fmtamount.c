/* A star amount's words -- the precision's are clang's `field precision' and `.*' --, and pointers to enumerations, for the
   driver gate (1.6.166) */
int printf(const char *, ...);
int scanf(const char *, ...);
void f(long l) {
  printf("%*d\n");
  printf("%.*d\n");
  printf("%*d\n", l, 1);
  printf("%.*d\n", l, 1);
  printf("%*.*d\n", 1, l, 1);
  printf("%1$*2$d\n", 1);
  printf("%1$.*2$d\n", 1);
}
enum EI { A };
enum EU { EUA = 4000000000u };
enum EL { ELA = -5000000000 };
enum UI { B };
enum UL { C = 5000000000 };
void h2(enum EI ei, enum EU eu, enum EL el, enum UI ui, enum UL ul, long l, unsigned u, const enum EI *cei) {
  scanf("%d", &ei);
  scanf("%u", &ei);
  scanf("%d %u", &ui, &ui);
  scanf("%d", cei);
  printf("%*d %d\n", 1L, 1, "x");
  printf("%.*d %d\n", 1L, 1, "x");
  printf("%*d %s\n", ei, 1, 2);
  printf("%.*d %s\n", ei, 1, 2);
  printf("%*d %s\n", ui, 1, 2);
  printf("%*d %s\n", ul, 1, 2);
  printf("%*d %s\n", u, 1, 2);
  printf("%d %*d %s\n", "a", l, 1, 2);
  printf("%*.*d %s\n", 1, el, 1, 2);
  printf("%n\n", &ei);
  printf("%p %p\n", &ei, ei);
}
