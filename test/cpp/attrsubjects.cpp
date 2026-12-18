// clang++'s words of an attribute by its subject: a file's object and a function
__attribute__((cold)) int v1;
__attribute__((pure)) int v2 = 1;
int v3 __attribute__((const));
static __attribute__((noinline)) const char *v4 = "x";
__attribute__((stdcall)) void f1();
bool __attribute__((fastcall)) f2(int a, bool b);
__attribute__((stdcall)) static int f3(void) { return 0; }
__attribute__((cold, zzqq)) int v5;
#define COLD __attribute__((cold))
COLD bool v6;
#define CC(n) __attribute__((n))
CC(pascal) void f4();
CC(zzqq) int v7;
// none: the attribute is the subject's
__attribute__((cold)) int g1();
__attribute__((unused)) static int v8;
int main() { return f3() + v4[0] + v8; }
