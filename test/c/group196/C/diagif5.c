#define DI(c, m) __attribute__((diagnose_if(c, m, "warning")))
void p(const char *s) DI(__builtin_strlen(s) > 3, "long");
void q(const char *s) DI(__builtin_strcmp(s, "x") == 0, "x");
void r(const char *s) DI(s[0] == 'a', "a");
void t(const char *s) DI(!s, "null");
void u(int x) DI(__builtin_constant_p(x), "constant");
void v(void *b) DI(__builtin_object_size(b, 0) < 4, "small");
int main(void) { char b[3]; int n = 4; p("abcd"); p("abc"); q("x"); q("y"); r("abc"); r("xbc"); t(0); u(3); u(n); v(b); return 0; }
