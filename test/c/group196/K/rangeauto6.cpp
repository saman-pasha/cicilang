#include <initializer_list>
extern "C" int printf(const char *, ...);
template <class T> int sum(T &r) { int n = 0; for (const auto x : r) n += x; for (auto const &y : r) n += y; for (auto z : r) { z *= 2; n += z; } for (auto &w : r) w++; return n; }
int main() { int m[2][3] = {{1, 2, 3}, {4, 5, 6}}; int n = 0; for (auto row : m) { row[0]++; n += row[0]; } for (const auto &row : m) for (const auto x : row) n += x; for (const auto *row : m) n += row[1];
  int r[3] = {1, 2, 3}; n += sum(r); int q[2] = {7, 8}; const int c[2] = {1, 2}; for (auto *p : (int *[2]){q, q + 1}) (*p)++; for (auto &&x : c) n += x; for (volatile auto v : q) { v = v + 1; n += v; }
  for (const int x : {1, 2, 3}) n += x; n += sum(q); printf("%d %d %d %d\n", n, r[0], q[0], q[1]); return 0; }
