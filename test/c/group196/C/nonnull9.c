static int printf(const char *f, ...) { return f != 0; }
int scanf(const char *f, ...) { return f != 0; }
int f(void) { return printf(0) + scanf(0); }
