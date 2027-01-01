extern "C" int printf(const char *, ...);
constexpr int tab[3] = { 5, 6, 7 };
constexpr int ct(int i) { return ::tab[i]; }
static_assert(ct(1) == 6, "");
int main() { printf("%d\n", ct(1)); }
