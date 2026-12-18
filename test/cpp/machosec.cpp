// a Darwin target's sections that Mach-O refuses in C++: a class's static member, defined and not (1.6.173), for the driver gate
struct K23 { static long m __attribute__((section("x"))); int n; };
struct K24 { static long m __attribute__((section("y"))); };
long K24::m = 3;
long g25 __attribute__((section("z")));
extern long g26 __attribute__((section("w")));
void f27(void) __attribute__((section("v")));
void f28(void) __attribute__((section("u")));
void f28(void) {}
int main() { static int s __attribute__((section("t"))) = 1; return s; }
struct S2 { [[gnu::section("q")]] static int m; int n; };
[[gnu::section("r")]] int c1 = 1;
