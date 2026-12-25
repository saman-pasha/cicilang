#include <cstdio>
#include <type_traits>
int main() {
    static_assert(std::is_same_v<decltype("abc"), const char (&)[4]>);
    static_assert(std::is_same_v<decltype(&"abc"), const char (*)[4]>);
    static_assert(std::is_same_v<decltype(*&"abc"), const char (&)[4]>);
    static_assert(std::is_same_v<decltype(L"abc"), const wchar_t (&)[4]>);
    static_assert(std::is_same_v<decltype(__func__), const char[5]>);
    static_assert(std::is_same_v<decltype((__func__)), const char(&)[5]>);
    static_assert(std::is_same_v<decltype(&__func__), const char(*)[5]>);
    auto p = &"hello"; auto q = &__func__; auto r = __func__;
    char b[sizeof __func__]; constexpr int k = sizeof __func__;
    printf("%zu %zu %s %zu %d\n", sizeof *p, sizeof *q, r, sizeof b, k);
}
