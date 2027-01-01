typedef unsigned long size_t; typedef unsigned char uint8_t; typedef unsigned short uint16_t; typedef unsigned uint32_t; typedef unsigned long uint64_t;
enum E { A, B }; enum class C : unsigned char { x, y };
struct P { uint8_t r; double w; static int cnt; P(int a, double b) : r(a), w(b) {} P &operator+=(int k) { r += k; r = r + k; return *this; } operator int() const { return r; } int at(unsigned i) const { return i; } };
int P::cnt = 3.0;
int def(unsigned u = 1, char c = 100);
size_t total(int m, int n, size_t s) {
  float f = n / 2.0;
  P q(n, n); q += s; q = P(1.5, 2); int z = q; z = q + 1l; z = q.at(n); short h = q;
  E e = A; int ei = e; unsigned eu = e; C cc = C::x; auto ci = static_cast<int>(cc); char ec = e;
  const char *str = "abc"; int len = str - str; bool bb = str && n; bb = n & 1; int bi = bb; char bc = bb;
  uint16_t u16 = n; u16 = u16 + 1; u16 += 1; u16 = u16 << 1; uint32_t u32 = u16 * u16; uint64_t u64 = n * u32; u64 = u32 * 4; u64 = n;
  int arr[] = {1, 2}; char c; for (auto a : arr) c = a; int sum = 0; for (auto &a : arr) sum += a * 1.5;
  auto lam = [n](double dd) { int r = dd; return r + n; }; z = lam(2) + lam(n); long ll = 1ll << n; z = 1l << n;
  double avg = static_cast<double>(sum) / n; avg = s; int tern = n > 0 ? s : 0; tern = n ? 1.5 : 2; tern = n ? c : 'a';
  return m + z + ei + eu + ci + ec + len + bb + bi + bc + u16 + u32 + u64 + sum + ll + avg + tern + f + h + def() + def(n);
}
