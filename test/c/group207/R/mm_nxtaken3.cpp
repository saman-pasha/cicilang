struct V { void a() noexcept {} void a(int) { throw 1; }
 void c() { static_assert(!noexcept(a(1))); }
 void d() { static_assert(noexcept(a())); }
 void e() { static_assert(!noexcept(this->a(1))); }
 int f() { return noexcept(a(1)) + 2 * noexcept(a()); } };
int main() { V v; return v.f() - 2; }
