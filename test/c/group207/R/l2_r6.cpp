#include <cstdio>
#include <string_view>
#include <span>
#include <string>
#include <vector>
#include <numeric>
#include <future>
namespace n1 {
std::string_view head(std::string_view s){ return s.substr(0,2); }
std::string_view trim(std::string_view s) { while (!s.empty() && s.front() == ' ') s.remove_prefix(1); while (!s.empty() && s.back() == ' ') s.remove_suffix(1); return s; }
const char *dat(std::string_view s) { return s.data(); } std::span<int> fr(std::span<int> s) { return s.first(2); } int &el(std::span<int> s) { return s[1]; } std::string_view nxt(std::string_view s) { auto k = s.find(','); return k == s.npos ? std::string_view() : s.substr(k + 1); }
std::vector<int>::iterator it(std::vector<int>::iterator i) { return i + 1; } int &at(std::vector<int>::iterator i) { return *i; }
std::string_view part(const std::string &s) { return std::string_view(s).substr(1); }
int go(){ int a[3] = { 1, 2, 3 }; std::vector<int> v{4, 5, 6}; std::string t = "xyz"; el(a) = 7; at(v.begin()) = 9; return head("hello").size() + trim("  ab ").size() * 10 + (dat("k")[0] == 'k') + fr(a).size() + (a[1] == 7) + (nxt("a,bc") == "bc") + *it(v.begin()) + v[0] + part(t).size(); }
}
namespace n2 {
int go() { std::vector<int> v{3, 1, 2}, w{9}; using std::swap; swap(v, w); std::swap(v[0], w[0]); std::ranges::swap(w[1], w[2]); std::ranges::swap(v, w); int a = 1, b = 2; std::ranges::swap(a, b); swap(a, b); std::span<int> s(v); auto it = std::ranges::begin(s); std::ranges::advance(it, 1); auto i2 = std::next(v.begin()); std::advance(i2, 1); return v[0] * 1000 + w[0] * 100 + *it * 10 + *i2 + std::accumulate(v.begin(), v.end(), 0) + a * 3 + std::ranges::distance(s) + std::ranges::size(s); }
}
namespace n3 {
int go(){ std::vector<int> v; v.push_back(1); return v[0]-1; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
}
