// 1.6.214: a structured binding over a string literal
extern "C" int printf(const char *, ...); template <class T> int f() { auto [a, b] = "q"; return a + b; }
int main() { auto [a, b] = "k"; auto &[c, d, e] = "xy"; const auto &[g, h] = "w"; auto &&[i, j] = L"m"; const auto [k, l] = u8"n"; const char *p = &c; printf("%c%d %c%c%d %c%d %d %d %d %d %d\n", a, b, c, d, e, g, h, (int)i, (int)k, (int)sizeof(i), (int)(&d - p), f<int>()); for (int n = 0; n < 2; n++) { auto [u, v] = "7"; printf("%c", u); } printf("\n"); }
