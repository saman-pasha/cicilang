extern "C" int f1(int a) __attribute__((deprecated("old")));
int f2(int a) __attribute__((deprecated("old2")));
int g1 = f1(1);
int g2 = f2(1);
int (*p1)(int) = f1;
struct S { int a = f1(2); int b; S() : b(f1(3)) {} };
int d(int x = f1(4));
auto l = [] { return f1(5); };
S s;
