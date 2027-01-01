struct V { void a() noexcept; void a(int); };
int main() { V v; static_assert(!noexcept(v.a(1))); static_assert(noexcept(v.a())); return 0; }
