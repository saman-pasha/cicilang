// what a temporary of the library gives that is not its own storage
#include <cstdio>
#include <functional>
#include <memory>
#include <string>
#include <vector>
static int rel() { int *p = std::make_unique<int>(3).release(); int n = *p; delete p; return n; }
static int elem() { const char *s = std::vector<const char *>{"one", "two"}[1]; return s[0]; }
static int fn() { int x = 4; int *p = std::function<int *()>([&] { return &x; })(); return *p; }
static int kept(const std::string &t) { std::string u = std::string(t).c_str(); std::string w = (t + "z").data(); return (int)(u.size() + w.size()); }
int main() { std::printf("%d %d %d %d\n", rel(), elem(), fn(), kept("abc")); return 0; }
