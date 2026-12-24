#include <functional>
#include <cstdio>
#include <any>
#include <optional>
static int inc(int x) { return x + 1; }
int main() {
    const std::function<int(int)> &g = [](int k) { return k * 2; }; std::printf("%d\n", g(4));
    const std::optional<int> &o = 5; const std::optional<long> &p = o; std::printf("%d %ld\n", *o, *p);
    const std::function<int(int)> &f = inc; std::printf("%d\n", f(4)); const std::function<int(int)> &h = &inc; std::printf("%d\n", h(4));
    return 0;
}
