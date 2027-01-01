int f(void);
int a(void) { return f(); }
int f(void) __attribute__((deprecated));
int b(void) { return f(); }
int v;
int c(void) { return v; }
extern int v __attribute__((deprecated));
int main(void) { return 0; }
int old(void);
int g(void) { return old(); }
int old(void) __attribute__((deprecated));
int h(void) { return old(); }
int nd(void);
int i(void) { nd(); return 0; }
int nd(void) __attribute__((warn_unused_result));
int j(void) { nd(); return 0; }
