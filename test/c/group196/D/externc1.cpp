extern "C" int f1(int); extern "C" int f1(long);
extern "C" { int f2(int);
  int f2(int, int) { return 1; } long f3(); }
extern "C" double f3(); int f4(int); extern "C" int f4(long);
extern "C" int f4(char);
namespace n { extern "C" int f1(int); extern "C" int f2(char); }
extern "C" int f5(int) { return 1; } int f5(long) { return 2; } int k = f5(1L);
extern "C" void f6(int *);
extern "C" void f6(const int *) {}
typedef int I; extern "C" int f7(int); extern "C" I f7(int); extern "C" int f7(const I); extern "C" int f8(int *); extern "C" int f8(int[3]); extern "C" int f9(int (*)(int)); extern "C" int f9(int(int)); extern "C" { static int f10(int) { return 1; } static int f10(long) { return 2; } }
int m = f7(1) + f10(1) + f10(1L);
