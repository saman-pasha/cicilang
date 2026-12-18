// clang's words of an attribute by its subject (-Wignored-attributes): a file's object and a function
__attribute__((__cold__)) int v1;
int v2 __attribute__((cold, unused));
static __attribute__((noinline)) const char *v3 = "x";
__attribute__((cold)) __attribute__((hot)) unsigned long v4[4];
static double v5 __attribute__((always_inline)) = 1.5;
static const char * __attribute__((nonnull)) v6 = 0;
__attribute__((cleanup)) int v7;
__attribute__((ms_struct)) int v8;
__attribute__((reentrant_capability)) int v19;
// the attribute's arguments change no word of an object
void cl(int *p);
__attribute__((cold(1))) int v9;
__attribute__((cleanup(cl))) int v10;
__attribute__((noinline(1, 2))) extern int v11;
// a calling convention that the target does not have
__attribute__((__stdcall__)) void f1(void);
void __attribute__((fastcall)) f2(int a, char *b);
int *f3() __attribute__((pascal));
__attribute__((stdcall)) static int f4(void) { return 0; }
__attribute__((stdcall, cold)) int f5(int);
__attribute__((cleanup)) void f6(void);
__attribute__((ms_struct)) int *f7(const char *s, ...);
// among the list's other words, in the tokens' order
__attribute__((cold, foo)) int v12;
__attribute__((foo, cold)) int v13;
// a name that a macro writes or is given
#define COLD __attribute__((cold))
COLD int v14;
#define DECL(t, n) __attribute__((hot)) t n
DECL(int, v15);
#define CC(n) __attribute__((n))
CC(stdcall) void f8(void);
// C's pure and const on an object, each once
__attribute__((pure)) int v16;
int v17 __attribute__((const));
// none: the attribute is the subject's
__attribute__((cold)) int g1(void);
__attribute__((unused)) static int v18;
typedef void fn_t(void);
__attribute__((cold)) fn_t g2;
struct P1 { char c; } __attribute__((ms_struct)) pv1;
typedef __attribute__((reentrant_capability)) int td1;
__attribute__((cold))
#ifdef NOPE
int s1;
#else
void s2(void);
#endif
#ifdef NOPE
__attribute__((cold)) int s3;
#endif
int main(void) { return f4() + v3[0] + (int)v5 + (v6 != 0) + v18; }
