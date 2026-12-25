int f(void) { static const char *s = __func__; static const char t[] = "x"; return !s + !t; }
const char *pp = __PRETTY_FUNCTION__;
int printf(const char *, ...);
int main(void) { static const char *const u = __func__; printf("%s|%s|%d\n", pp, u, f()); return 0; }
