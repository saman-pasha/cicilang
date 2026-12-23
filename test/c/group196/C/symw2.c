__attribute__((section("abc"))) int s1 = 3;
__attribute__((section("abc"))) const int s2 = 3;
__attribute__((section("abc"))) int s3(void) { return 1; }
__attribute__((section("b1"))) int b1;
__attribute__((section("b1"))) int b2 = 1;
__attribute__((section("b1"))) const int b3 = 1;
__attribute__((section("b1"))) extern const int b4;
__attribute__((section("f1"))) int f1(void) { return 1; }
__attribute__((section("f1"))) int f2(void);
__attribute__((section("f1"))) int f3 = 1;
__attribute__((section("c1"))) const char c1[] = "abc";
__attribute__((section("c1"))) const char *const c2 = "a";
__attribute__((section("c1"))) const char *c3 = "a";
void g(void) { static int l1 __attribute__((section("b1"))) = 1;
    static const int l2 __attribute__((section("b1"))) = 1; }
int wr1(int) __attribute__((weakref("x")));
static int wr2(int) __attribute__((weakref));
static __attribute__((weak)) int sw;
static __attribute__((weak)) int sf(void) { return 1; }
int main(void) { return s1 + s2; }
