#include <string>
#include <functional>
#include <optional>
#include <vector>
#include <cstdio>
int twice(int x) { return 2 * x; }
int main() { const char *p = "abc"; char a[4] = "xyz"; const std::string &s = p; const std::string &t = a; const std::string &u = "lit"; std::string &&v = p; const std::function<int(int)> &f = twice; const std::optional<int> &o = 5; int x = 7; const std::optional<int> &q = x;
  std::printf("%s %s %s %s %d %d %d\n", s.c_str(), t.c_str(), u.c_str(), v.c_str(), f(4), *o, *q); const char *names[2] = {"one", "two"}; size_t n = 0; for (const std::string &w : names) n += w.size(); for (std::string w : names) n += w.size() * 10; std::printf("%zu\n", n); return 0; }
