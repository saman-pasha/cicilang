// the twin of values.c over std:: (1.6.130): clang++ builds it over libc++ and it prints values.expect
#include <bitset>
#include <cstddef>
#include <cstdio>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <variant>

template <class T> static std::size_t hash(const T &x) { return std::hash<T>()(x); }

int main() {
    std::string s = "hello", s2 = "hello", s3 = "hellp";
    std::string_view v = "hello";
    std::printf("%d %d %d\n", hash(s) == hash(s2), hash(s) == hash(s3), hash(s) == hash(v));
    std::string e;
    std::string_view ev;
    std::printf("%d %d\n", hash(e) == hash(ev), hash(e) == hash(s));
    std::string big = "a string of more than fifteen characters";
    std::string_view bigv = "a string of more than fifteen characters";
    std::printf("%d\n", hash(big) == hash(bigv));
    std::bitset<70> b, b2, b3;
    b.set(69);
    b2.set(69);
    b3.set(68);
    std::printf("%d %d\n", hash(b) == hash(b2), hash(b) == hash(b3));
    std::optional<int> o = 7, o2 = 7, o3 = 8, oe, oe2;
    std::printf("%d %d %d %d %d\n", hash(o) == hash(o2), hash(o) == hash(o3), hash(oe) == hash(oe2), hash(o) == hash(oe), hash(o) == hash(7));
    std::optional<double> od = 2.5, od2 = 2.5;
    std::printf("%d %d\n", hash(od) == hash(od2), hash(od) == hash(2.5));
    o3.reset();
    std::printf("%d\n", hash(o3) == hash(oe));
    std::variant<int, double> x = 3, y = 3.0, z = 3;
    std::printf("%d %d\n", hash(x) == hash(z), hash(x) == hash(y));
    std::variant<int, long> a = 3, a2 = 3L;
    std::variant<std::monostate, int> m1, m2, m3 = 5;
    std::printf("%d %d %d\n", hash(a) == hash(a2), hash(m1) == hash(m2), hash(m1) == hash(m3));
    std::printf("%d %d %d\n", hash(0.0) == hash(-0.0), hash(1.5) == hash(2.5), hash(1.5) == hash(1.5));
    std::unique_ptr<int> p = std::make_unique<int>(5);
    std::unique_ptr<int> q;
    std::shared_ptr<int> sp = std::make_shared<int>(6);
    std::shared_ptr<int> sq;
    std::printf("%d %d %d\n", hash(p) == hash(p.get()), hash(sp) == hash(sp.get()), hash(q) == hash(sq));

    std::printf("%d %d %d %d\n", p ? 1 : 0, q ? 1 : 0, !p, !q);
    if (p && !q) std::printf("p and not q\n");
    if (q || sq) std::printf("one of the empty ones\n"); else std::printf("neither\n");
    std::printf("%d %d %d %d\n", p == nullptr, q == nullptr, p != nullptr, nullptr == q);
    std::printf("%d %d %d %d %d\n", p == nullptr, q == nullptr, nullptr != p, sp == nullptr, sq == nullptr);
    std::printf("%d %d %d %d\n", sp ? 1 : 0, sq ? 1 : 0, sp == nullptr, sq == nullptr);
    std::printf("%d %d %d %d %d %d\n", p == 0, q == 0, p != 0, 0 == q, sp == 0, 0 != sq);
    std::printf("%d %d %d %d %d %d %d %d\n", p < nullptr, p > nullptr, p <= nullptr, p >= nullptr, q < nullptr, q > nullptr, q <= nullptr, q >= nullptr);
    std::printf("%d %d %d %d %d %d %d %d\n", nullptr < p, nullptr > p, nullptr <= q, nullptr >= q, sp < nullptr, sp > nullptr, sq <= nullptr, sq > nullptr);
    std::printf("%d %d %d %d\n", sq < nullptr, sq >= nullptr, sp <= nullptr, sp >= nullptr);
    p.reset();
    std::printf("%d %d\n", p ? 1 : 0, p == nullptr);
    std::optional<double> on;
    std::printf("%d %d %d %d\n", od ? 1 : 0, on ? 1 : 0, !od, !on);
    int passes = 0;
    while (od) { od.reset(); passes++; }
    for (; !on; on = 1.5) passes++;
    do passes++; while (od);
    std::printf("%d %d\n", passes, on && !od ? 1 : 0);

    std::variant<int, double, char> vv;
    std::printf("%zu %zu %d\n", std::variant_size_v<decltype(vv)>, std::variant_size_v<decltype(x)>, std::variant_npos == (std::size_t)-1);

    std::multiset<int> ms;
    for (int i = 0; i < 12; i++) ms.insert(i % 4);
    auto r = ms.equal_range(2);
    int n = 0;
    for (auto at = r.first; at != r.second; ++at) n += *at == 2;
    std::printf("%d %d\n", n, *r.second);
    auto r9 = ms.equal_range(9);
    std::printf("%d %d\n", r9.first == r9.second, r9.first == ms.end());
    std::set<int> st;
    st.insert(5);
    st.insert(7);
    auto rs = st.equal_range(5);
    std::printf("%d %d\n", *rs.first, *rs.second);
    auto r6 = st.equal_range(6);
    std::printf("%d %d\n", r6.first == r6.second, *r6.first);
    std::multimap<int, long> mm;
    mm.insert({1, 10});
    mm.insert({2, 20});
    mm.insert({1, 11});
    auto rm = mm.equal_range(1);
    long sum = 0;
    for (auto at = rm.first; at != rm.second; ++at) sum += at->second;
    std::printf("%ld %d\n", sum, rm.second->first);

    int c = s.compare(1, 3, v);
    std::printf("%d %d %d\n", c < 0 ? -1 : c > 0, v.compare(0, 5, s), s.compare(0, 5, v));
    return 0;
}
