extern int old __attribute__((deprecated("o"))); typedef int oldt __attribute__((deprecated("t"))); struct __attribute__((deprecated("s"))) olds { int a; };
int f(void) { return _Alignof(old) + sizeof(old); }
int g(void) { return _Alignof(oldt) + sizeof(struct olds) + __alignof__(old); }
