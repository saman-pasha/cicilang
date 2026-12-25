#include <cstdio>
template <class T> int n(T) { __typeof__("four") q = "four"; return sizeof q; }
int main() {
    __typeof__("abc") x = "xyz"; __typeof__(L"ab") w = L"yz"; const __typeof__("a") *p = &"b";
    printf("%zu %zu %s %s %d\n", sizeof x, sizeof w, x, *p, n(1));
}
