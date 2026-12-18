/* AN ATTRIBUTE THAT CLANG DOES NOT KNOW, for the driver gate (1.6.167; lk_attrs.h): GNU's syntax and the brackets', the
   nearest name where clang has one in that syntax and scope, a scope corrected, a name normalized, a list of several lines,
   a name that a macro writes or is given, a library header's macro, an argument that its macro drops, and the groups that
   the preprocessor skipped. Each line's words are clang's */
#include <lk_attrs.h>
#define UNUSED __attribute__((unsed))
#define ATTR(x) __attribute__((x))
#define NORET [[noretrun]]
#define WRAP(d) d
#define NAME unsed
#define GOOD unused
#define IGNORE(x)
#define STR(x) #x
__attribute__((noretrun)) void f1(void);
__attribute__((unsed)) static int v1;
int g1(void) __attribute__((warn_unused_reslt));
__attribute__((zzzqqq)) int k3;
struct __attribute__((pcked)) S1 { char c; int i; };
__attribute__((__noretrun__)) void f2(void);
__attribute__((__noreturn)) void f3(void);
__attribute__((noreturn__)) void f4(void);
__attribute__((_noreturn_)) void f5(void);
__attribute__((hott)) void f6(void);
__attribute__((unsed, noretrun,
               hott, cold)) void f7(void);
__attribute__((format(printf, 1, 2), unusd)) void f8(const char *, ...);
__attribute__((force_align_arg_pointer)) void f9(void);
__attribute__((__unused__, __cold__)) void f10(void);
__attribute((unsed)) static int v2;
__attribute__((____host____)) void f11(void);
__attribute__((nakde)) void f12(void);
[[noretrun]] void b1(void);
[[__noretrun__]] void b2(void);
[[gnu::noretrun]] void b3(void);
[[__gnu__::__noretrun__]] void b4(void);
[[gnuu::noreturn]] void b5(void);
[[gnuu::noretrun]] void b6(void);
[[clan::noretrun]] void b7(void);
[[clang::noreturn]] void b8(void);
[[_Clang::__unsed__]] int b9;
[[_Clang::optnon]] void b10(void);
[[foo::bar]] int b11;
[[riscw::unused]] int b12;
[[gnu::unused, gnu::unsed, clang::nodiscrd]] int b13;
[[gnu::unsed(1, 2)]] int b14;
int b15 [[gnu::unsed]];
[[maybe_unusd]] int b16;
[[deprecated("x"), depreated("y")]] int b17;
[[omp::directive(parallel)]] int b18;
[[gnu::hott]] void b19(void);
[[gnu::unused]] [[maybe_unused]] [[clang::optnone]] void b20(void);
[[gn::unused]] int b21;
[[gnuu::__noretrun__]] void b22(void);
struct [[gnu::pcked]] S2 { int a [[gnu::unsed]]; };
enum E3 { A3 [[deprected]] };
int p1(int a [[maybe_unusd]]) { [[fallthrugh]]; return a; }
UNUSED static int m1;
ATTR(noretrun) void m2(void);
NORET void m3(void);
WRAP(__attribute__((cold_)) void m4(void);)
__attribute__((NAME)) static int m5;
__attribute__((GOOD)) static int m6;
IGNORE(__attribute__((unsed))) static int m7;
const char *m8 = STR(__attribute__((unsed)));
LK_ATTR static int m9;
LK_WRAP(noretrun) void m10(void);
__attribute__((LK_ANAME)) static int m11;
LK_BR void m12(void);
LK_KNOWN static int m13;
const const int d1 __attribute__((unsed)) = 1;
#if 0
__attribute__((unsed)) int s1;
#endif
#ifdef NOPE
__attribute__((optimize("O3"))) void s2(void);
const const int s3 = 1;
#elif defined(__clang__)
__attribute__((optimize("O3"))) void s4(void);
#else
__attribute__((unsed2)) void s5(void);
#endif
int main(void) { return v1 + v2 + m1 + m5 + m6 + m7 + m9 + m11 + m13 + d1; }
