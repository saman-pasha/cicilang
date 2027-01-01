int old() __attribute__((deprecated("use neu"))); int neu();
int gv = old(); int f(int x = old());
struct S { int m = old(); };
int (*fp)() = &old;
int main() { return neu(); }
