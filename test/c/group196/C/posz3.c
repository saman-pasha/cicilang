#define PO(n) __attribute__((pass_object_size(n)))
int a2(void *p PO(0)) { return 0; }
int b1(void *const p PO(0)) { return __builtin_object_size(p, 0); }
int main(void) { char b[3]; int (*f)(void *const) = b1; return b1(b) + f(b); }
