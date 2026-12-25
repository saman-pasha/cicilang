int f(int) noexcept(sizeof(int) == 8); int g(int) noexcept(sizeof(int) == 4); constexpr bool b = false; int h() noexcept(b); struct S { int m() noexcept(b); static int s() noexcept(!b); };
int main() { static_assert(!noexcept(f(1))); static_assert(noexcept(g(1))); static_assert(!noexcept(h())); static_assert(!noexcept(S().m())); static_assert(noexcept(S::s())); return 0; }
