template <int N> void t(int c) { if (c > N) __builtin_verbose_trap("cat", N ? "x" : "y"); }
constexpr char buf[] = "buf text"; constexpr const char *p = buf + 4;
int main(int c, char **) { t<3>(c); if (c > 4) __builtin_verbose_trap("cat", p); if (c > 5) __builtin_verbose_trap("cat", &buf[4]); return 0; }
