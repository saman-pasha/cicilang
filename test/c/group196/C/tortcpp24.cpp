// a grid of a game of life, a priority queue on arrays, function objects, references to arrays, overloads on const
extern "C" int printf(const char *, ...);
template <int H, int W> class Grid { bool c_[H][W] = {}; public: using Row = bool[W]; const Row &operator[](int y) const { return c_[y]; } Row &operator[](int y) { return c_[y]; }
  int around(int y, int x) const { int n = 0; for (int dy = -1; dy <= 1; ++dy) for (int dx = -1; dx <= 1; ++dx) if (dy || dx) n += c_[(y + dy + H) % H][(x + dx + W) % W]; return n; }
  Grid next() const { Grid g; for (int y = 0; y < H; ++y) for (int x = 0; x < W; ++x) { int n = around(y, x); g[y][x] = n == 3 || (n == 2 && (*this)[y][x]); } return g; }
  int alive() const { int n = 0; for (const auto &r : c_) for (bool b : r) n += b; return n; } bool operator==(const Grid &o) const { for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) if (c_[y][x] != o.c_[y][x]) return false; return true; }
  template <int N> static Grid from(const char *const (&rows)[N]) { Grid g; for (int y = 0; y < N; y++) for (int x = 0; rows[y][x]; x++) g[y][x] = rows[y][x] == '#'; return g; }
  void show() const { for (auto &r : c_) { for (auto b : r) printf("%c", ".#"[b]); printf("\n"); } } };
template <class T, int Cap, class Less> class Heap { T d_[Cap]; int n_ = 0; Less lt_; void swap_(T &a, T &b) { T t = a; a = b; b = t; }
public: explicit Heap(Less l = Less()) : lt_(l) {} bool empty() const { return !n_; } void push(const T &t) { int i = n_++; d_[i] = t; while (i && lt_(d_[i], d_[(i - 1) / 2])) { swap_(d_[i], d_[(i - 1) / 2]); i = (i - 1) / 2; } }
  T pop() { T r = d_[0]; d_[0] = d_[--n_]; for (int i = 0;;) { int l = 2 * i + 1, m = i; if (l < n_ && lt_(d_[l], d_[m])) m = l; if (l + 1 < n_ && lt_(d_[l + 1], d_[m])) m = l + 1; if (m == i) break; swap_(d_[i], d_[m]); i = m; } return r; } };
struct Edge { int to, w; }; struct Graph { Edge e[6][3]; int n[6]; }; constexpr Graph gr = {{{{1, 7}, {2, 9}, {5, 14}}, {{0, 7}, {2, 10}, {3, 15}}, {{0, 9}, {3, 11}, {5, 2}}, {{1, 15}, {2, 11}, {4, 6}}, {{3, 6}, {5, 9}}, {{0, 14}, {2, 2}, {4, 9}}}, {3, 3, 3, 3, 2, 3}};
int main() { auto g = Grid<6, 6>::from({".#....", "..#...", "###..."}); auto h = g; for (int i = 0; i < 4; ++i) h = h.next(); h.show(); printf("%d %d\n", h.alive(), g == h); const auto &cg = g; printf("%d %zu\n", cg[2][1], sizeof cg[0]);
  int dist[6]; for (int &d : dist) d = 1 << 20; struct Q { int d, v; }; auto cmp = [](const Q &a, const Q &b) { return a.d < b.d; }; Heap<Q, 32, decltype(cmp)> q(cmp); dist[0] = 0; q.push({0, 0});
  while (!q.empty()) { auto [d, v] = q.pop(); if (d > dist[v]) continue; for (int i = 0; i < gr.n[v]; i++) if (const auto &[to, w] = gr.e[v][i]; d + w < dist[to]) { dist[to] = d + w; q.push({dist[to], to}); } } for (int d : dist) printf("%d ", d); printf("\n"); }
