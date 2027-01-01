#include <stdint.h>
constexpr unsigned char U = 300;
constexpr float F = 0.1;
constexpr double D = 1 / 3;
constexpr int N = 4;
constexpr const int *P = &N;
constexpr int A[] = { 1, 2.5 };
constexpr char S[2] = "abc";
constexpr int G = 2.0;
constexpr double E = 3;
constexpr float H = 16777217;
constexpr unsigned K = -1;
constexpr int L = 3u;
constexpr bool B = 2;
constexpr void *V = 0;
constexpr char *W = "a";
constexpr struct { int a; char b; } Q = { 1.5, 400 };
constexpr int64_t M = 1LL << 40;
constexpr long double LD = 0.1L;
constexpr float FF = 0.5;
constexpr double DD = 0.1f;
int nc = 3; constexpr int R = nc;
void g(int n) { constexpr int k = n; constexpr int j = N + 1; static constexpr int s = 5;
  constexpr char c = 'ab'; constexpr volatile int v = 1; constexpr int *q = &nc; }
constexpr _Atomic int at = 1; struct fl { int n; volatile int v; }; constexpr struct fl fl = { 1 };
