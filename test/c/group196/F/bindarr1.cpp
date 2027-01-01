// structured bindings over an array of arrays: each name a row, by reference and of a copy
extern "C" int printf(const char *, ...);
struct S { int g[2][3]; };
template <class T, class U> struct same { static constexpr bool value = false; };
template <class T> struct same<T, T> { static constexpr bool value = true; };
template <class T> int rows(T &m) { auto &[a, b] = m; auto [c, d] = m; a[1] += 100; return a[1] + b[2] + c[1] + d[2] + (int)sizeof c; }
int file[2][2] = {{1, 2}, {3, 4}};
int main() {
  int m[2][3] = {{1, 2, 3}, {4, 5, 6}};
  auto &[r0, r1] = m;
  r0[2] = 9;
  static_assert(same<decltype(r0), int[3]>::value);
  auto [x, y, z] = r1;
  auto [c0, c1] = m;
  c0[0] = 50;
  const auto &[k0, k1] = m;
  static_assert(same<decltype(k0), const int[3]>::value);
  auto &&[q0, q1] = m;
  q1[1] = 70;
  printf("%d %d %d %d %d %d %d %d\n", m[0][2], x, y, z, c0[0], m[0][0], k1[1], (int)sizeof c1);
  int (*p)[2][3] = &m;
  auto &[z0, z1] = *p;
  for (int &v : z1) v++;
  printf("%d %d %d\n", z0[2], m[1][0], c1[0]);
  S s{{{1, 2, 3}, {4, 5, 6}}};
  auto [g] = s;
  auto &[h] = s;
  h[1][2] = 60;
  auto &[g0, g1] = s.g;
  auto [e0, e1] = s.g;
  printf("%d %d %d %d %d\n", g[1][2], g1[2], g0[1], e1[2], (int)sizeof g);
  int t[2][2][2] = {{{1, 2}, {3, 4}}, {{5, 6}, {7, 8}}};
  auto [t0, t1] = t;
  int sum = 0;
  for (auto &[u, v] : t) sum = sum * 10 + u[1] + v[0];
  for (auto [u, v] : t) u[0] = v[1] = 0;
  printf("%d %d %d %d\n", t1[1][0], t0[0][1], sum, t[1][1][1]);
  auto &[f0, f1] = file;
  f1[1] = 44;
  printf("%d %d\n", rows(m), file[1][1]);
  char w[2][4] = {"abc", "xyz"};
  auto [w0, w1] = w;
  w0[0] = 'A';
  printf("%s %s %s\n", w0, w1, w[0]);
  return 0;
}
