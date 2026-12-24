// the const of a typedef's name and of a class's const member in a library template's body: the overload it calls
#include <cstdio>
#include <functional>
#include <optional>
#include <tuple>
#include <utility>
struct F { int operator()() { return 1; } int operator()() const { return 2; } };
typedef const F CF;
struct H { const F f; F g; H() : f(), g() {} int operator()() { return 3; } int operator()() const { return 4; } };
int main() {
    CF cf{}; H h; const H ch;
    std::printf("%d %d %d\n", std::invoke(cf), std::ref(cf)(), std::cref(cf)());
    std::printf("%d %d %d %d\n", std::invoke(h.f), std::invoke(h.g), std::invoke(ch.f), std::invoke(ch.g));
    std::pair<CF, F> p{}; std::tuple<CF, F> t{}; std::optional<CF> o(std::in_place);
    std::printf("%d %d %d %d %d\n", std::invoke(p.first), std::invoke(p.second), std::invoke(std::get<0>(t)), std::invoke(std::get<1>(t)), std::invoke(*o));
    std::printf("%d %d %d\n", std::apply(cf, std::tuple<>{}), std::apply(h.f, std::tuple<>{}), std::ref(h)());
    auto n = std::bind(cf); const auto m = std::bind(cf); auto q = std::bind(F{});
    std::printf("%d %d %d\n", n(), m(), q());
    return 0;
}
