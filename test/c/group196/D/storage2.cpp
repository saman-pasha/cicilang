// ... in C++ ([dcl.stc]/1, [dcl.inline]/5, [dcl.constexpr]/1)
int x(int a, inline int b);
int y(int a, static int b);
int z(extern int b);
int zt(typedef int b);
int zu(_Thread_local int b);
int zw(int a, _Noreturn int b);
int b1(constexpr int b);
int b2(thread_local int b);
int b4(int x, static const int b, extern volatile int c);
int b5(const static int b);
int b6(unsigned static int b);
struct S { int a; };
int b7(struct S static b);
int b8(int static b);
int main(void) { return zz; }
