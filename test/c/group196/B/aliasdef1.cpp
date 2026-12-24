// GCC's alias of a function that the unit defines, before it and after it, in C++ (1.6.214)
extern "C" { int g() { return 2; } int ali() __attribute__((alias("g"))); }
int f() { return 1; }
int f() __attribute__((alias("g")));
int h() __attribute__((alias("g")));
int h() { return 3; }
int k() __attribute__((weak, alias("g")));
int k(int) { return 3; }
int use() { return ali() + k(); }
