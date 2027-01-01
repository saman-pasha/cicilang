int (*p)(const char *, ...) __attribute__((format(printf, 1)));
typedef int (*P)(const char *, ...) __attribute__((format(printf, 1)));
struct S { int (*m)(const char *, ...) __attribute__((format(printf, 1))); };
int f(const char *, ...) __attribute__((format(printf, 1)));
