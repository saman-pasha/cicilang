#define V(fmt, ...) g(fmt, __VA_ARGS__)
#define RET(x) return x
int g(const char *, ...);
int f(void) { V("x"); return 0; }
int f2(void) { return RET(3); }
int f3(void) { RET(); }
