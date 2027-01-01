int cmp(const char *s, char *const t, const int n) { int k = 0; while (*s++ != "a") k++; if (*t == "b") k++; if (n == "c") k++; if (s[0] == "d") k++; return k; }
enum E { A }; int cm2(const enum E e, const unsigned char *u) { return (e == "a") + (*u == "b") + (*u == 0L); }
