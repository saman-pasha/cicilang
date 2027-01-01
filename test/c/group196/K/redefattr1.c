__attribute__((noinline)) int f(void) { return 1; }
__attribute__((noinline)) int f(void) { return 2; }
__attribute__((section("d"), noinline)) __attribute__((cold)) static int g(void) { return 1; }
static int g(void) { return g() + 2; }
__attribute__((aligned(8))) int o = 1;
int o = 2;
