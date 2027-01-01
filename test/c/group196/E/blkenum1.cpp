// a block enumeration alone in its file whose values name the constants of the block (1.6.219)
constexpr int g = 3;
struct S { int f1() { constexpr const int &lr = g; constexpr int k = 2; int x = 2; enum { C = lr, D = k }; return C + D + x; } };
int main() { return S().f1(); }
