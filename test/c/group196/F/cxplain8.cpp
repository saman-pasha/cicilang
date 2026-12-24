extern "C" int printf(const char *, ...);
constexpr int f(int x) { return x + 1; } int f(long x) { return (int)x + 2; }
constexpr int a = f(3);
static_assert(f(1) == 2);
int main() { constexpr int b = f(4); int arr[f(2)]; printf("%d %d %d\n", a, b, (int)sizeof arr); }
