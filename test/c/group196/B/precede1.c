int f1(void) { return 1; }
int f1(void) __attribute__((used));
int f1(void) __attribute__((visibility("hidden"), weak));
__attribute__((noinline)) int f1(void);
__attribute__((noinline)) int f2(void) { return 1; }
__attribute__((noinline, cold)) int f2(void);
int f3(void);
int f3(void) { return 1; }
int f3(void);
int f3(void) __attribute__((unused, zzz, warn_unused_result, pure));
[[gnu::weak]] int f3(void);
[[nodiscard]] int f3(void);
_Noreturn void f4(void) { for (;;); }
__attribute__((noreturn)) void f4(void);
int v1 = 1;
extern int v1 __attribute__((weak));
int v2;
extern int v2 __attribute__((weak));
extern int v3;
extern int v3 __attribute__((weak));
int v1 __attribute__((aligned(16)));
int v4 = 3;
extern int v4 __attribute__((section("abc")));
extern int v4 __attribute__((unused));
struct S { int a; };
struct __attribute__((packed)) S;
struct S __attribute__((aligned(8)));
struct __attribute__((deprecated)) S;
enum E { A };
enum __attribute__((packed)) E;
typedef int T;
typedef int T __attribute__((unused));
int f6x(void) { return 1; }
