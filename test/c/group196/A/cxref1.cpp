#include <cstdio>
static int g = 5; static int arr[2] = {1, 2};
constexpr int &r = g; static constexpr int (&a)[2] = arr; constexpr int *const &p = nullptr;
int main() { r = 7; a[1] = 4; static constexpr int &q = g; q++; constexpr int (&b)[2] = arr; b[0] = 9; printf("%d %d %d\n", g, arr[0], arr[1]); }
