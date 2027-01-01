#include <cstdio>
#include <string>
static auto &gs = "global";
static const auto &gc = "global2";
template <class T> int tl(T) { auto &z = "abcd"; const auto &n = __func__; return sizeof z * 10 + sizeof n; }

int main() {
    auto &a = L"ab"; auto &&b = "abc"; const auto &c = u8"xy"; auto &d = U"xyz"; auto *e = "ptr"; auto f = "val";
    printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof a, sizeof b, sizeof c, sizeof d, sizeof(e), sizeof(f), sizeof gs);
    printf("%s %s %d %zu %s\n", gs, b, tl(1), sizeof gc, "");
    auto l = [&] { return sizeof a + sizeof(gs); };
    int n = 0; for (auto ch : "hey") n += ch; auto &h = "for"; for (auto &ch : h) n += ch;
    std::string s = b; s += a[0] == L'a' ? "yes" : "no";
    auto &x = "pr", &y = "qr";
    printf("%zu %d %s %zu %zu\n", l(), n, s.c_str(), sizeof x, sizeof y);
}
