#include <vector>
#include <string>
#include <cstdio>
#include <algorithm>
int main() {
  const int c = 5; constexpr long k = 7; char ch = 'a'; short sh = 3; int i = 4; unsigned u = 9; long l = 10; float f = 1.5f;
  std::vector<int> a{c, k, ch, sh, i, 'b', true};
  std::vector<double> d{1, 2.5, 3.5f, f, c};
  std::vector<unsigned char> uc{0xff, 0x80, 255};
  std::vector<float> fl{1.0f, 2.5, 3, 0.1};
  std::vector<long> b{1, i, sh, u, l};
  std::vector<std::vector<int>> vv{{1, 2}, {c}, {}};
  a = {1, c}; a.insert(a.end(), {7, 8, k}); std::string st{'a', 'b', 99};
  int mx = std::max({1, i, c});
  std::printf("%zu %zu %d %zu %zu %zu %s %d\n", a.size(), d.size(), (int)uc[0], fl.size(), b.size(), vv.size(), st.c_str(), mx);
  return 0;
}
