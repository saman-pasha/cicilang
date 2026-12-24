extern "C" int printf(const char *, ...);
static const struct { const char *n; int a; } tests[] = { { "a", 1 }, { "b", 2 } };
int main() { for (const auto &t : tests) printf("%s %d\n", t.n, t.a); for (auto t : tests) printf("%s %d\n", t.n, t.a); const auto &x = tests[1]; printf("%s\n", x.n); auto y = tests[0]; printf("%s\n", y.n); }
