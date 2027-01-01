// C++'s operators over a pointer whose operand is an assignment's, a comma's or an auto of a call's value (1.6.71), of one
// pointer type, or an integer
#include <cstdio>
int arr[8] = {0, 1, 2, 3, 4, 5, 6, 7};
int *mid() { return arr + 4; }
int main() {
    int *p = arr + 6, *q = arr, *r = nullptr; int k = 1;
    auto m = mid();
    long d1 = p - (r = q), d2 = p - ((void)k, q), d3 = p - m, d4 = m - (k += 1, arr);
    std::printf("%ld %ld %ld %ld %d %d %d\n", d1, d2, d3, d4, *((r = arr) + 2), (int)(m == arr + 4), (int)((k = 3, p) > m));
    return 0;
}
