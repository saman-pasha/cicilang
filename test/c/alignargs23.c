/* alignargs23.c: C23's alignas and [[gnu::aligned]] with an argument that clang refuses, and constexpr objects, which are
   integer constants, for the driver gate (1.6.174) */
constexpr int k3 = 3;
constexpr int k4 = 4;
int y = 2;
alignas(3) int a1 = 1;
alignas(y) int a2 = 2;
alignas(k3) int a3 = 3;
alignas(k4) int a4 = 4;
[[gnu::aligned(3)]] int a5 = 5;
[[__gnu__::__aligned__(10)]] int a6 = 6;
[[gnu::aligned(k4)]] int a7 = 7;
int g1 __attribute__((aligned(k3))) = 8;
int g2 __attribute__((aligned(k4))) = 9;
int f(void) { return a1 + a2 + a3 + a4 + a5 + a6 + a7 + g1 + g2; }
