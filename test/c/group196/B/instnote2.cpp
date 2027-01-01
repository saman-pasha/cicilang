#include <vector>
#include <cstring>
#include <cstdio>
template <class T> struct Buf { std::vector<T> v; char raw[4]; void clr() { memset(raw, 0, 8); } T get() const { T r = 1.5; return r; } };
template <class T> T sum(const std::vector<T> &v) { T s = 0.5; for (auto x : v) s += x; return s; }
int main() {
  Buf<int> b; b.v.push_back(3); b.clr();
  Buf<const char *> *q = nullptr;
  std::printf("%d %d %d\n", b.get(), sum(b.v), q == nullptr);
  return 0;
}
