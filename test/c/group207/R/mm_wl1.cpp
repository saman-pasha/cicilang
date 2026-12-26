#include <cstdio>
#include <locale>
#include <map>
struct H { std::map<int, std::locale> m; H(); ~H(); int n() const; };
H::H() { m[1] = std::locale::classic(); m.emplace(2, std::locale()); }
H::~H() { std::printf("~H "); }
int H::n() const { return (int)m.size() + (m.at(1) == m.at(2)); }
int main() { H h; std::printf("%d\n", h.n()); }
