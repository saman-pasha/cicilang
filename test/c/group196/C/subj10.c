enum { W = 3 };
struct S { int a : W __attribute__((cold)); int b : 1 + 2 __attribute__((noinline)); int c : sizeof(int) __attribute__((unsed)); int d : 3 __attribute__((cold)); };
int f(int), g(int) __attribute__((packed));
__attribute__((packed)) int f1(int), g1(int);
__attribute__((unsed)) int f2(int), g2(int);
int f3(int) __attribute__((packed)), g3(int) __attribute__((unsed));
__attribute__((packed)) int f4(int), v4;
int *f5(int), (*g5)(int) __attribute__((packed));
