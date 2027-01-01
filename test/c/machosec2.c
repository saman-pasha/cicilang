/* machosec2.c: sections that macros write on a Darwin target, each Mach-O's fault with clang's note of the macro (1.6.174) */
#define SECN "z"
#define SEC __attribute__((section("bad")))
#define SEC2(x) __attribute__((section(x)))
#define SECM SECN
int q1 SEC = 1;
int q2 SEC2("nope") = 2;
int q3 SEC2(SECN) = 3;
int q4 __attribute__((section(SECM))) = 4;
int q5 SEC2("__DATA,__ok") = 5;
int f(void) { return q1 + q2 + q3 + q4 + q5; }
