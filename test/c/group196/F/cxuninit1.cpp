constexpr int un(bool b) { int a;
  if (b) a = 1;
  return a; }
static_assert(un(true) == 1);
constexpr int x4 = un(false);
