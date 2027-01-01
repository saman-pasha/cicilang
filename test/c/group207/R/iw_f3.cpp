#include <cstdio>
#include <functional>
#include <vector>
#include <utility>
#include <tuple>
#include <algorithm>
#include <string>
#include <string_view>
#include <array>
int iw_first = iw_undeclared;   // an error of the file first, after which the check goes on from one function to the next
namespace n1 {
std::reference_wrapper<const int> f() { std::vector<int> m{1, 2}; for (const auto &p : m) return std::cref(p); static int z; return std::cref(z); }
int go() { return f() - 1; }
}
namespace n2 {
const int *f() { std::vector<int> m{1, 2}; for (const auto &p : m) return &p; return nullptr; }
int go() { return *f() - 1; }
}
namespace n3 {
const int &f() { std::vector<int> m{1, 2}; for (const auto &p : m) return p; static int z; return z; }
int go() { return f() - 1; }
}
namespace n4 {
std::reference_wrapper<const int> f() { std::pair<int, int> m{1, 2}; const auto &p = m; return std::cref(p.second); }
int go() { return f() - 1; }
}
namespace n5 {
std::reference_wrapper<const int> f() { std::pair<int, int> m{1, 2}; const auto &[a, b] = m; return std::cref(b); }
int go() { return f() - 1; }
}
namespace n6 {
const int *f() { std::tuple<int, int> m{1, 2}; auto &x = std::get<1>(m); return &x; }
int go() { return *f() - 2; }
}
namespace n7 {
const int &f(const int &a) { const int &r = std::max(a, 3); return r; } const int *g(int a, int b) { const int &r = std::max(a, b); return &r; }
int go() { return *g(1, 2) - 2; }
}
namespace n8 {
std::string_view f() { std::string s = "abc"; std::string_view p = s; return p.substr(1); }
int go() { return f().size(); }
}
namespace n9 {
std::string_view f() { std::string_view p; { std::string s = "abc"; p = s; p = p.substr(1); } return p.substr(0, 1); }
int go() { return f().size(); }
}
namespace n10 {
const int *f() { std::array<int, 3> a{1, 2, 3}; return a.begin(); }
int go() { return *f(); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
}
