int f(int) { return 1; }
int f(double) __attribute__((deprecated));
int f(int) __attribute__((deprecated));
namespace n { int f(int) __attribute__((deprecated)); }
int v = 1;
namespace n { extern int v __attribute__((deprecated)); }
int main() { return f(1); }
