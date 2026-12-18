// the subjects that the walk tells in every scope (1.6.169): a block's object of automatic storage, a parameter, a member, a
// typedef, a record at its key and after its body, an enumeration, an enumerator and a label; a declaration of two
// declarators, each an object's; a type that is a typedef's name or a record's; a list after a definition's parameters; a
// bit-field, a block's static object, a parameter of no name and a list before a label's name; a block's extern object, the
// file's object for clang
typedef long T;
struct R { int m; };
void s1(void) { __attribute__((cold)) int v; (void)v; }
void s2(void) { int v __attribute__((cold)) = 1; (void)v; }
void s3(int a) { if (a) { double * __attribute__((cold)) v = 0; (void)v; } }
void s5(__attribute__((cold)) int p);
void s6(int a, char *p __attribute__((cold))) { (void)a; (void)p; }
void s7(int a __attribute__((cold)), int b __attribute__((hot)));
struct S8 { __attribute__((cold)) int m; };
struct S9 { int a; char *m __attribute__((cold)); int b : 3; };
union U10 { unsigned m[2] __attribute__((cold)); int b; };
typedef int t11 __attribute__((cold));
__attribute__((cold)) typedef int t12;
typedef __attribute__((cold)) int *t13;
void s14(void) { typedef int v14 __attribute__((cold)); }
struct __attribute__((cold)) S15 { int m; };
struct S16 { int m; } __attribute__((cold));
union __attribute__((cold)) U17 { int m; };
enum __attribute__((cold)) E18 { e18a };
enum E19 { e19a } __attribute__((cold));
enum E20 { e20a __attribute__((cold)) };
enum E21 { e21a, e21b __attribute__((cold)) = 3, e21c };
void s22(void) { l: __attribute__((cold)); goto l; }
void s23(int a) { { m: __attribute__((cold)); } if (a) goto m; }
__attribute__((cold)) int d24, d25;
int __attribute__((cold)) d26, *d27, d28[2];
int d29 __attribute__((cold)), d30;
int d31, d32 __attribute__((cold));
int * __attribute__((cold)) d33, d34;
__attribute__((unsed)) int d35, d36;
__attribute__((nonnull, cold)) int d37, d38;
__attribute__((cold, section(1), noinline)) int d39, d40;
__attribute__((cold)) int d41 = 1, d42 = 2;
void s43(void) { __attribute__((cold)) int v, w; (void)v; (void)w; }
struct S44 { __attribute__((cold)) int m1, m2; int m3 __attribute__((cold)), m4; };
typedef __attribute__((cold)) int t45, t46;
__attribute__((alias)) int d47, d48;
__attribute__((address_space)) int d49, d50;
__attribute__((cold)) T y51;
struct R y52 __attribute__((cold));
T y53(void) __attribute__((stdcall));
T * __attribute__((cold)) y54;
void s55(void) { __attribute__((cold)) T v; (void)v; }
struct S56 { T m __attribute__((cold)); };
void s57(T p __attribute__((cold)));
int g58(int a) __attribute__((cold)) { return a; }
int g59(int a) __attribute__((stdcall)) { return a; }
int g60(int a) __attribute__((unsed)) { return a; }
int g61(int a) __attribute__((cold, hot)) { return a; }
int g62(int a) __attribute__((alias)) { return a; }
int g63(int a) __attribute__((section(1))) { return a; }
int g64(int a) __attribute__((cold)) __attribute__((noinline)) { return a; }
int g65(int a) __attribute__((__cold__)) { return a; }
int g66(int a) __attribute__((common)) { return a; }
int g67(int a) __attribute__((device)) { return a; }
__attribute__((hot)) int g68(int a) __attribute__((cold)) { return a; }
void g70(void) __attribute__((cold))
{ }
__attribute__((common)) int g71(int a) __attribute__((cold)) { return a; }
typedef int t72 __attribute__((common));
void s73(void) { int v __attribute__((section("x"))); (void)v; }
struct S74 { int m __attribute__((section("x"))); };
void s75(int p __attribute__((section("x"))));
int o76 __attribute__((section("x"))) = 1;
enum E77 { e77a __attribute__((section("x"))) };
struct __attribute__((section("x"))) S78 { int m; };
void s79(void) { l: __attribute__((section("x"))); goto l; }
struct S80 { int a; unsigned m : 5 __attribute__((cold)); };
struct S81 { __attribute__((cold)) long m : 7; char c; };
struct S82 { int m : 3 __attribute__((section("x"))); };
void s83(void) { static int v __attribute__((cold)); (void)v; }
int s84(int a) { while (a) { __attribute__((cold)) static short v = 2; a = v - 2; } return a; }
void s85(void) { static long v __attribute__((common)); (void)v; }
void s86(long __attribute__((cold)), int b);
static int s87(int a, __attribute__((cold)) char *);
void s88(int a) { __attribute__((cold)) x: if (a) return; }
void s89(int a) { __attribute__((cold)) x: __attribute__((hot)); if (a) goto x; }
void s90(void) { static int v __attribute__((used)); (void)v; }
void cl91(int *p);
void s91(void) { static int v __attribute__((cleanup(cl91))); (void)v; }
void s92(void) { extern int w92 __attribute__((cold)); (void)w92; }
void s93(void) { extern int w93 __attribute__((section("x"))); (void)w93; }
int s94(int a) { if (a) { __attribute__((pure)) extern short w94; a = w94; } return a; }
void s95(void) { extern char * __attribute__((hot)) w95, z95 __attribute__((cold)); (void)w95; (void)z95; }
int main(void) { return 0; }
