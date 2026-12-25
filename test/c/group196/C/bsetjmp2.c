// 1.6.214: the arguments of GCC's setjmp builtins
static void *buf[5]; void a(void) { __builtin_longjmp(buf, 2);
 } void b(void) { int n = 1; __builtin_longjmp(buf, n);
 } int c(void) { return __builtin_setjmp();
 } int e(void) { __builtin_longjmp(buf, 1);
 }
