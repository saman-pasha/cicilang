constexpr int sw(int k) { int r = 0; switch (k) { case 1: r++; case 2: r += 10; break; case 3 ... 5: r = 5; default: r += 100; } return r; }
static_assert(sw(1) == 11 && sw(2) == 10 && sw(4) == 105); static_assert(sw(9) == 100);
constexpr int s2(int k) { switch (k) { case 3 ... 5: return 5; default: return 100; } } static_assert(s2(9) == 100 && s2(3) == 5);
constexpr int s3(int k) { int r = 0; switch (k) { case 1: r = 1; default: r += 100; } return r; } static_assert(s3(9) == 100 && s3(1) == 101);
constexpr int s4(int k) { int r = 0; switch (k) { default: r += 100; case 1: r += 1; } return r; } static_assert(s4(9) == 101 && s4(1) == 1);
int main() {}
