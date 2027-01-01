int p(int, int); int p(int a, int b = 2) { return a + b; }
int q(int a, int b); int q(int a, int b = 3); int q(int a = 1, int b); int q(int a, int b) { return a * b; }
namespace n { int r(int, int = 4); int r(int a = 5, int b); int r(int a, int b) { return a - b; } }
static int t(int); static int t(int a = 9) { return a; }
int main() { return p(3) + q() + q(2) + n::r() + t() - 5 - 3 - 6 - 1 - 9; }
