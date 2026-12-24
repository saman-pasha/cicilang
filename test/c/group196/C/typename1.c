// storage words and function specifiers in a type's name (1.6.196)
int a(void) { return sizeof(static int); }
int b(void) { return sizeof(inline int); }
int c(void) { return (static int)3; }
int d(void) { return (register int)3; }
int e(void) { return sizeof(int static); }
int f(void) { return sizeof(int inline); }
int g(void) { return sizeof(_Noreturn int); }
int i(void) { return _Generic(1, static int: 2, default: 3); }
