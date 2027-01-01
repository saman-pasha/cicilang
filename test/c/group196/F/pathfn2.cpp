#include <string>
#include <vector>
#include <map>
#include <algorithm>
#include <functional>
#include <cstdio>
void pr(const std::string &s) { printf("[%s]", s.c_str()); } bool sh(const std::string &a, const std::string &b) { return a.size() < b.size(); } std::string up(std::string s) { for (char &c : s) c -= 32; return s; } int ln(const std::string &s) { return s.size(); } int kv(const std::pair<const std::string, int> &p) { return p.second; } int sum(const std::vector<int> &v) { int t = 0; for (int x : v) t += x; return t; }
template <class F, class T> auto app(F f, const T &t) { return f(t); }
int main() { std::vector<std::string> v = {"ccc", "a", "bb"}; std::sort(v.begin(), v.end(), sh); std::for_each(v.begin(), v.end(), pr); std::transform(v.begin(), v.end(), v.begin(), up); std::for_each(v.begin(), v.end(), pr); std::vector<int> n(3); std::transform(v.begin(), v.end(), n.begin(), ln); std::map<std::string, int> m{{"x", 4}, {"y", 5}};
 printf(" %d %d %d %d %d\n", n[2], app(ln, "four"), app(sum, n), app(kv, *m.begin()), std::invoke(ln, "abcde")); std::function<int(const std::string &)> f = ln; printf("%d %d\n", f("ab"), (int)std::count_if(v.begin(), v.end(), [](const std::string &s) { return ln(s) > 1; })); }
