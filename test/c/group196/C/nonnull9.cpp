static int printf(const char *, ...) { return 0; }
namespace n { int scanf(const char *, ...); }
struct S { int sprintf(char *, const char *); };
extern "C" int vprintf(const char *, __builtin_va_list);
int f(S s, __builtin_va_list ap) { return printf(0) + n::scanf(0) + s.sprintf(0, 0) + vprintf(0, ap); }
