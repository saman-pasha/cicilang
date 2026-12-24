extern int a __attribute__((used)), b, c __attribute__((retain));
__attribute__((used, retain)) extern int d, e;
extern int f1(int) __attribute__((used));
extern const int g __attribute__((__used__));
extern int h[] __attribute__((used));
extern int (*fp)(int) __attribute__((used));
extern __attribute__((used)) int i; int i;
int j __attribute__((used));
extern __thread int k __attribute__((used));
__attribute__((used)) extern struct S *s;
extern int m __attribute__((used, cold));
extern int n __attribute__((unused, used, section("x")));
void q(void) { __attribute__((used)) extern int r, r2;  }
