struct C2 { operator int() noexcept; operator double(); C2(int) noexcept; C2(double); };
int main() { C2 c(1); static_assert(noexcept((int)c)); static_assert(!noexcept((double)c)); static_assert(noexcept(C2(1)) && !noexcept(C2(1.5)));  static_assert(noexcept(static_cast<int>(c)));  int i; static_assert(noexcept(i = c)); return 0; }
