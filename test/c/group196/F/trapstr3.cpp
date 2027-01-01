struct S { const char *m; constexpr const char *get() const { return m; } };
constexpr S s{"held"};
int main(int c, char **) { if (c > 4) __builtin_verbose_trap("cat", s.get()); return 0; }
