extern "C" int printf(const char *, ...);
constexpr unsigned h(unsigned h) { for (char c : "abc") h = (h ^ c) * 16777619u; return h; }
template <class T> int count(T t) { int n = 0; for (auto x : "xyxyx") n += x == t; return n; }
struct P { int a, b; };
int main() {
    for (char c : "abc") printf("%d ", c); for (const char &c : "de") printf("%c", c ? c : '.'); for (auto c : L"wx") printf(" %d", (int)c); for (auto &c : u8"\u00e9") printf(" %d", (int)c); printf("\n");
    for (char16_t c : u"\u20ac!") printf("%d ", c); for (char32_t c : U"a\U0001F600") printf("%d ", (int)c); printf("%u %d\n", h(7u), count('x')); static_assert(h(7u) != 7u);
    const char *p = nullptr; for (const char &c : "keep") { p = &c; break; } printf("%s\n", p); for (char c : "") printf("[%d]", c); for (int i = 0; char c : "ab") printf("%d%c ", i++, c ? c : '0'); printf("\n");
    for (int x : (int[]){4, 5, 6}) printf("%d ", x); for (auto [a, b] : (P[]){{1, 2}, {3, 4}}) printf("%d%d ", a, b); printf("\n");
}
