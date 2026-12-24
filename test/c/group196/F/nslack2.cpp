int f(int) { return 1; } int f(double) { return 2; } int h(int) { return 3; }
namespace n { int k = 3; }
int main() { int a = n::f(3); int b = n::h(1); return a + b; }
