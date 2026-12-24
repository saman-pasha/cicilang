constexpr int p2(const int *p, int n) { return p[n]; }
constexpr int arr[3] = {1, 2, 3};
constexpr int a10 = p2(&arr[1], 5);
