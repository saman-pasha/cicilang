constexpr const char *msg(int k) { return k ? "one" : "zero"; }
int main(int c, char **) {
    if (c > 5) __builtin_verbose_trap("cat" + 1, msg(1) + 1);
    if (c > 6) __builtin_verbose_trap(__func__, 1 ? "abc" + 1 : msg(0));
    return 0;
}
