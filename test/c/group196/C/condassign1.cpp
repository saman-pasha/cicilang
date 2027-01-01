// 1.6.214: C++'s conditional takes an assignment as its last operand
extern "C" int printf(const char *, ...);
struct Sets { int up[6], size[6]; constexpr Sets() : up{}, size{} { for (int i = 0; i < 6; ++i) up[i] = i, size[i] = 1; } constexpr int find(int x) { return up[x] == x ? x : up[x] = find(up[x]); } constexpr bool join(int a, int b) { a = find(a), b = find(b); return a == b ? false : (size[a] += size[b], up[b] = a, true); } };
constexpr int parts() { Sets s; int c = 6; c -= s.join(0, 1), c -= s.join(2, 1), c -= s.join(0, 2), c -= s.join(4, 5); return c * 10 + s.size[s.find(1)]; } static_assert(parts() == 33);
int set(int *p, int k) { return k == 0 ? 0 : p[k] = set(p, k - 1) + 2; } int step(int &a, int b) { return b ? a += b : a -= 3; } int gnu(int x, int y) { return x ?: y = 9; }
int main() { Sets s; s.up[3] = 2; s.up[2] = 1; int r = s.find(3); printf("%d %d %d\n", r, s.up[3], s.up[2]); int p[4]{}; printf("%d %d %d\n", set(p, 3), p[1], p[2]); int a = 10; printf("%d %d %d\n", step(a, 5), step(a, 0), a); int x = 1, y = 2, z = 3; (x < y ? x : z) = 7; x > 100 ? y = 1 : z = 5; true ? x : y = 4; printf("%d %d %d %d\n", x, y, z, gnu(0, 1)); }
