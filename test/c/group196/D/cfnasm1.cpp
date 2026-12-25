extern "C" int a(int) asm("aa"); extern "C" int a(int);
extern "C" int *b(int) asm("bb"); extern "C" int *b(int x) { static int i; i = x; return &i; }
extern "C" int c(int, ...) asm("cc"); extern "C" int c(int);
extern "C" int d(int) noexcept; extern "C" int d(int) noexcept;
extern "C" { int e(int) asm("ee"); } namespace n { extern "C" int e(long); }
extern "C" int d2(int); extern "C" int d2(int) noexcept;
extern "C" int d3(int) noexcept; extern "C" int d3(int);
extern "C" int x1(int, ...) noexcept; extern "C" int x1(int);
extern "C" int x2(int, ...); extern "C" int x2(int, ...) noexcept;
extern "C" int x3(int, ...) noexcept; extern "C" int x3(int, ...);
extern "C" int x4(int) noexcept; extern "C" int x4(int, ...);
extern "C" int x5(int, ...) noexcept(false); extern "C" int x5(int, ...);
extern "C" int x6(int, ...) noexcept; extern "C" int x6(int, ...) noexcept(true);
extern "C" int x7(int, ...) noexcept(false); extern "C" int x7(int);
extern "C" int *s(int) asm("ss"); extern "C" char *s(int);
