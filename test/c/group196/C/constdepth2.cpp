constexpr int down(int n) { return n == 0 ? 0 : down(n - 1); }
static_assert(down(511) == 0);
constexpr int deep = down(600);
constexpr int divs(int n) { return n == 0 ? 1 / n : divs(n - 1); }
constexpr int e = divs(14);
constexpr int g = divs(9);
constexpr int h = divs(10);
