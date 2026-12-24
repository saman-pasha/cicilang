int old() __attribute__((unavailable("use neu"))); int neu();
int f(int x = old());
struct S { int m = old(); };
int (*fp)() = &old;
int main() { return neu(); }
