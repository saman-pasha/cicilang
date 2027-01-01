/* after an error clang says no unused name of the file, and a function's own words still (1.6.214) */
static int un(void);
static int un2(void) { return 1; }
static int un3(void);
struct __attribute__((section("x"))) S78 { int m; };
int f(void) { int a; typedef int t; return un3(); }
