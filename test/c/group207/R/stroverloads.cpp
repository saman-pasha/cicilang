// a text converts to a string and to a view of its own characters alone (1.6.218): the first overload declared was taken, with no word
#include <cstdio>
#include <string>
#include <string_view>
int k(const std::string &) { return 1; }
int k(const std::wstring &) { return 2; }
int k(const std::u16string &) { return 3; }
int k(const std::u32string &) { return 4; }
int m(std::u32string_view) { return 5; }
int m(std::string_view) { return 6; }
struct S { int v; S(const std::wstring &) : v(7) {} S(const std::string &) : v(8) {} };
int main() { const wchar_t *w = L"w"; S a("x"), b(L"x"); std::printf("%d %d %d %d %d %d ", k("a"), k(L"a"), k(u"a"), k(U"a"), m(U"b"), m("b")); std::printf("%d %d %d %d %ld\n", k(w), a.v, b.v, std::stoi(L"1234"), std::stol(L"-56")); }
