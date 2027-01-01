/* __builtin_va_list is a type name wherever one may stand (1.6.170): an unnamed parameter, a pointer to a function, a member */
int f1(char *, __builtin_va_list);
int f2(__builtin_va_list);
int f3(__builtin_va_list, int);
int f4(const char *, __builtin_va_list) __attribute__((format(printf, 1, 0)));
typedef int (*fp5)(char *, __builtin_va_list);
struct S { int (*m)(__builtin_va_list); };
int f6(__builtin_va_list ap) { return f2(ap); }
int f7(char *b, ...) { __builtin_va_list ap; __builtin_va_start(ap, b); int r = f1(b, ap) + f4("%d\n", ap); __builtin_va_end(ap); return r; }
int main(void) { return sizeof(__builtin_va_list) > 0 ? 0 : 1; }
