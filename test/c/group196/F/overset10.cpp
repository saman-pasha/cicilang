int g(int a) { return a + 1; } int g(double a) { return 40; } template <class T> T h(T a) { return a * 2; } typedef int (*FP)(int); struct S { FP f; int k; }; namespace n { int g(int) { return 9; } int g(long) { return 10; } }
int main() { double (*p)(int) = h; return 0; }
