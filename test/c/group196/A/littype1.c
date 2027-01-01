#include <stdio.h>
#include <wchar.h>
static const char g[] = "global";
int main(void) {
    __typeof__("abc") x = "xy";
    __typeof__(L"abc") w = L"xy";
    char (*p)[4] = &"abc";
    printf("%d %d %zu %zu %zu\n", _Generic(&"abc", char (*)[4]: 1, default: 2), _Generic(&L"abc", wchar_t (*)[4]: 1, default: 2), sizeof x, sizeof w, sizeof *p);
    printf("%s %ls %c %zu %zu\n", x, w, (*p)[1], sizeof *&"hello", sizeof(("hello")));
    printf("%d\n", _Generic("abc", char *: 1, const char *: 2, default: 3));
    printf("%d %zu\n", _Generic(&u8"ab", char (*)[3]: 1, unsigned char (*)[3]: 3, default: 2), sizeof(__typeof__("abcdef")));
    return 0;
}
