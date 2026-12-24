int f(int) { return 1; } int f(double) { return 2; }
namespace n { typedef long f; int k = 3; }
int main() { return (int)n::f(3) + n::k; }
