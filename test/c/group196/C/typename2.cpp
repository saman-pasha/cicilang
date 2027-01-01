// storage words and function specifiers in a type's name in C++ (1.6.196)
int a() { return sizeof(static int); }
int b() { return sizeof(inline int); }
int c() { return (static int)3; }
int d() { return (register int)3; }
int e() { return sizeof(int static); }
int f() { return sizeof(int inline); }
int g() { return sizeof(inline int*); }
int h() { return alignof(extern int); }
