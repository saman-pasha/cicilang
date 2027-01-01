// a floating literal out of an integer type's range, by a const object's type and by a parameter's (1.6.214)
const int x = 3.5;
const int y = 1e20;
constexpr int z = 2.5;
int f(const int a) { return a; }
struct S { const int m; S() : m(1e20) {} };
const int g() { return 1e20; }
int main() { const int q = 3.5, w(1e20); static const unsigned char c = 1e9; f(1e20); const int k[2] = {(int) 1.5, 1}; return x + y + z + q + w; }
