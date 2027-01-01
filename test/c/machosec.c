/* a Darwin target's sections that Mach-O refuses, at each declaration that writes one, and those it takes (1.6.173), for the
   driver gate */
long g25 __attribute__((section("z")));
extern long g26 __attribute__((section("w")));
void f27(void) __attribute__((section("v")));
void f28(void) __attribute__((section("u")));
void f28(void) {}
int main(void) { static int s __attribute__((section("t"))) = 1; return s; }
#define SEC(x) __attribute__((section(x)))
int a1 SEC("q");
int a2 __attribute__((section("__DATA" ",__ok")));
int a3 __attribute__((section("__DATA,__x,bogus")));
int a4 __attribute__((section("__DATA,__thisnameislongerthan16")));
int a5 __attribute__((unused, section("p"), used));
int a6 __attribute__((__section__("o")));
int g(void) { return a1 + a2 + a3 + a4 + a5 + a6; }
#define SECNAME "s"
int a7 __attribute__((section(SECNAME))) = 7;
int a8 __attribute__((section(SECNAME))) = 8;
int h(int a) { int b[2]; b[3] = a; return b[0] + a7 + a8; }
