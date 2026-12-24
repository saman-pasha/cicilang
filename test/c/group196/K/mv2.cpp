// functions of several versions in C++ (1.6.214): their Itanium symbols with clang++'s suffixes
extern "C" int printf(const char *, ...);
extern "C" int strcmp(const char *, const char *);
__attribute__((target("default"))) int f(int a) { return a; }
__attribute__((target("sse2"))) int f(int a) { return a + 1; }
int f(int a, int b) { return a * b; }
__attribute__((target("default"))) static double s(double a) { return a; }
__attribute__((target("sse2,sse"))) static double s(double a) { return a / 2; }
__attribute__((target_clones("sse2", "default"))) int c(int a) { static int n = 1; n += a; return n; }
extern "C" int f_sse2(int) __asm__("_Z1fi.sse2"); extern "C" int f_def(int) __asm__("_Z1fi"); extern "C" int f_if(int) __asm__("_Z1fi.ifunc");
extern "C" int c_0(int) __asm__("_Z1ci.sse2.0"); extern "C" int c_1(int) __asm__("_Z1ci.default.1");
int main() {
  printf("%d %d %g\n", f(1), f(2, 3), s(3.0));
  printf("%d %d %d\n", f_sse2(1), f_def(1), f_if(1));
  printf("%d ", c(1)); printf("%d ", c_0(1)); printf("%d\n", c_1(1));
  return 0; }
