// the same objects with no typedef: const written at the declaration
#include <algorithm>
#include <cstdio>
#include <functional>
#include <map>
#include <optional>
#include <tuple>
#include <utility>
struct F { int operator()() { return 1; } int operator()() const { return 2; } };
struct P { bool operator()(int) { return true; } bool operator()(int) const { return false; } };
int main() {
    const F f{}; F g{}; const P p{}; P q{}; int a[3] = {1, 2, 3};
    std::printf("invoke %d %d\n", std::invoke(f), std::invoke(g));
    std::printf("ref %d %d cref %d\n", std::ref(f)(), std::ref(g)(), std::cref(g)());
    std::printf("apply %d %d\n", std::apply(f, std::tuple<>{}), std::apply(g, std::tuple<>{}));
    auto b = std::bind(f); const auto c = std::bind(g); std::printf("bind %d %d\n", b(), c());
    std::printf("count_if %d %d\n", (int)std::count_if(a, a + 3, p), (int)std::count_if(a, a + 3, q));
    std::pair<const F, F> pr{}; std::printf("pair %d %d\n", pr.first(), pr.second());
    std::pair<const F, F> *pp = &pr; std::printf("pair %d %d\n", std::invoke(pp->first), std::invoke(pp->second));
    std::optional<const F> o(std::in_place); std::printf("optional %d %d\n", (*o)(), std::invoke(*o));
    std::tuple<const F, F> t{}; std::printf("tuple %d %d\n", std::get<0>(t)(), std::invoke(std::get<0>(t)));
    std::map<int, const F> m; m.emplace(1, F{}); std::printf("map %d\n", m.begin()->second());
    std::function<int()> h = f; std::printf("function %d\n", h());
    return 0;
}
