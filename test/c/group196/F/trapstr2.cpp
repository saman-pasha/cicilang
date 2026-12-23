constexpr const char *msg(int i) { return i ? "one" : "zero"; }
int main(int c, char **) { if (c > 3) __builtin_verbose_trap("cat", msg(1)); return 0; }
