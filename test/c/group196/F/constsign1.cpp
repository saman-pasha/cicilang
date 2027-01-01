#include <string_view>
constexpr const char *names[] = {"abc"}; static_assert(names[0][1] == 'b');
constexpr char rows[2][4] = {"abc"}; static_assert(rows[0][1] == 'b'); static_assert(rows[1][0] == 0);
constexpr char one[4] = {"\xfe"}; static_assert(one[0] == '\xfe' && one[3] == 0);
constexpr unsigned char uc[] = "\xff"; static_assert(uc[0] == 255);
constexpr signed char sc[] = {"\xff"}; static_assert(sc[0] == -1);
constexpr char8_t u8[] = u8"\u00e9"; static_assert(u8[0] == 0xc3);
constexpr wchar_t w[] = L"\u00e9"; static_assert(w[0] == 0xe9);
constexpr const char *hi = "\xff\x01"; static_assert(__builtin_strcmp(hi, "\x7f") > 0); static_assert(__builtin_memcmp(hi, "\xff\x01", 2) == 0);
constexpr std::string_view sv{"\xc3\xa9z"}; static_assert(sv.size() == 3); static_assert(sv[0] == '\xc3');
constexpr std::string_view tail = sv.substr(1); static_assert(tail[0] == '\xa9'); static_assert(sv.find('\xa9') == 1);
constexpr const char *pick(int k) { const char *t = "\xe9q"; return t + k; }
constexpr const char *g = pick(0);
constexpr const char *g1 = pick(1);
extern "C" int printf(const char *, ...);
int main() {
    printf("%d %d %d %s\n", (unsigned char)g[0], g[1], *g1, g1);
    printf("%d %zu %d\n", (unsigned char)sv.data()[0], sv.size(), (unsigned char)tail.data()[0]);
    printf("%d %d\n", uc[0], sc[0]);
}
