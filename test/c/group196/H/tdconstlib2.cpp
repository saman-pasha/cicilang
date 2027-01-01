// the same through a container's const member and an algorithm's object
#include <algorithm>
#include <cstdio>
#include <functional>
#include <map>
#include <memory>
#include <vector>
struct F { int f() { return 1; } int f() const { return 2; } bool operator()(int) { return true; } bool operator()(int) const { return false; } };
typedef const F CF;
struct Node { const std::vector<int> v; std::vector<int> w; Node() : v{1, 2}, w{3} {} };
int main() {
    CF cf{}; Node n; int a[3] = {1, 2, 3};
    std::printf("%d %d\n", (int)std::count_if(a, a + 3, cf), (int)std::count_if(a, a + 3, F{}));
    std::map<int, CF> m; m.emplace(1, F{}); std::printf("%d\n", m.begin()->second.f());
    auto sp = std::make_shared<CF>(); std::unique_ptr<CF> up(new F); std::printf("%d %d\n", sp->f(), up->f());
    std::printf("%d %d\n", *std::begin(n.v), *std::begin(n.w));
    std::printf("%d %d\n", std::mem_fn(static_cast<int (F::*)() const>(&F::f))(cf), (int)std::is_const<std::remove_pointer_t<decltype(std::data(n.v))>>::value);
    return 0;
}
