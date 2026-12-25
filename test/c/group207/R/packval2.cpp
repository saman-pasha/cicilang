// the common category of two orders: libc++'s own template with a value parameter after its pack (1.6.218)
#include <compare>
extern "C" int printf(const char *, ...);
int main() { std::strong_ordering o = std::compare_three_way{}(3, 5); static_assert(std::three_way_comparable_with<int, long>); printf("%d\n", (int) (o < 0)); return 0; }
