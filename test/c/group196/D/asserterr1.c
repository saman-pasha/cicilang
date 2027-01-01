int g(void);
_Static_assert(sizeof(foo_t) == 4,
  "x");
_Static_assert(
  _Alignof(int) == 4 &&
  sizeof(bar_t) == 4,
  "x");
int f(void) {
  _Static_assert(sizeof(baz_t)
    == 4, "x");
  return 0; }
