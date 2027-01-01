// a library template's own class with a const member: std::begin over a const member container, a node's const key
#include <cstdio>
#include <iterator>
#include <type_traits>
#include <vector>
#include <map>
#include <set>
#include <string>
struct K { int v; int id() { return 1; } int id() const { return 2; } bool operator<(const K &o) const { return v < o.v; } };
typedef const std::vector<int> CV;
int main() {
    CV v{1, 2, 3};
    std::printf("%d %d %d\n", (int)std::is_same<decltype(std::begin(v)), std::vector<int>::const_iterator>::value, (int)std::is_const<std::remove_pointer_t<decltype(std::data(v))>>::value, (int)std::size(v));
    std::map<K, int> m; m[K{1}] = 5; std::set<K> s{K{2}};
    std::printf("%d %d\n", m.begin()->first.id(), s.begin()->id());
    for (auto &[k, x] : m) std::printf("%d %d\n", k.id(), x);
    typedef const std::string CS; CS str = "abc"; std::printf("%c %zu %d\n", *std::begin(str), std::size(str), (int)std::is_const<std::remove_reference_t<decltype(str[0])>>::value);
    return 0;
}
