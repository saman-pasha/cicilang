// a structured binding, and C++23's alias, as a for's first part
extern "C" int printf(const char *, ...);
struct O { bool h; int v; };
struct Q { bool h; int v; Q(int x) : h(true), v(x) { printf("make "); } Q(const Q &) = default; ~Q() { printf("end %d\n", v); } };
struct T { int a, b, c; };
Q mq() { return 1; }
T mt(int k) { return {k, k + 1, k + 2}; }
constexpr int f(int n) { int s = 0; for (auto [i, j, k] = T{0, 1, 2}; i < n; i++, j += 2, k += 3) s += i * 100 + j * 10 + k; return s; }
static_assert(f(1) == 12 && f(2) == 147);
int main() {
  int t = 0;
  for (auto [i, j] = Q{1}; j < 3; j++) t += i + j;
  for (auto [i, j] = mq(); j < 3; j++) { if (j == 2) continue; t += i + j; }
  O o{true, 0};
  for (auto &[i, j] = o; j < 3; j++) t += i + j;
  for (auto [i, j] = o; j < 9; j++) { if (j == 7) break; t += i + j; }
  for (const auto &[a, b, c] = mt(4); t < 60; t += c) printf("%d ", a + b);
  int m[2][2] = {{1, 2}, {3, 4}};
  for (auto [i, j] = m; j[0] < 5; j[0]++) t += i[0] + j[0];
  for (auto &&[i, j] = m; int k = 3 - i[1]; i[1]++) t += k;
  for (auto [i, j, k] = mt(0); i < 2; i++) for (auto [i, j, k] = mt(1); k > 1; k--) printf("%d%d%d ", i, j, k);
  auto g = [&] { int s = 0; for (auto [i, j] = o; j-- > 0;) s += j; return s; };
  printf("%d %d %d %d %d\n", t, o.v, m[0][1], g(), f(4));
  return 0;
}
