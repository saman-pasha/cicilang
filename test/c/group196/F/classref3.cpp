#include <string>
#include <string_view>
#include <vector>
#include <functional>
#include <cstdio>
struct L { ~L() { std::printf("~L "); } };
static int inc(int x) { return x + 1; }
std::string mk(int n) { return std::string(n, 'x'); }
int main() {
    const std::string &s = "hello"; std::string &&t = "wor"; t += "ld"; const std::string_view &v = "sv"; char b[] = "buf"; const std::string &u = b; b[0] = 'z';
    const std::string_view &w = s; const std::string &x = mk(3); const std::string &y{"brace"}; const std::string &z("paren"); const std::string &q = {"a", 1}; const std::string &r = {'p', 'q'};
    const std::function<int(int)> &f = inc; const std::function<int(int)> &g = [](int k) { return k * 2; }; const std::vector<int> &vi = {1, 2, 3}; std::vector<std::string> &&vs = {"m", "n"};
    std::printf("%s %s %d %s %d %s %s %s %s %s %d %d %zu %zu\n", s.c_str(), t.c_str(), (int)v.size(), u.c_str(), (int)w.size(), x.c_str(), y.c_str(), z.c_str(), q.c_str(), r.c_str(), f(4), g(4), vi.size(), vs.size());
    for (const std::string &e : {"i", "j"}) std::printf("%s", e.c_str()); std::printf("\n");
    return 0;
}
