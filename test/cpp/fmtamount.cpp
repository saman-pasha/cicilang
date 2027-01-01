// A scoped enumeration as a star amount and behind a pointer, for the driver gate (1.6.166)
extern "C" int printf(const char *, ...);
extern "C" int scanf(const char *, ...);
enum class EI : int { A };
enum class EU : unsigned { A };
enum class EL : long { A };
enum UI : int { B };
enum UL : long { C };
void h(EI ei, EU eu, EL el, UI ui, UL ul, long l, unsigned u, const EI *cei) {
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
