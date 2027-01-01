extern "C" int printf(const char *, ...);
constexpr char buf[] = "buf text"; constexpr char b2[6] = {"ab"}; constexpr wchar_t w[] = L"xy"; static_assert(buf[4] == 't' && sizeof(buf) == 9 && b2[5] == 0 && w[1] == L'y'); constexpr int cnt(const char *s) { int n = 0; while (*s) n += *s++ == 't'; return n; } static_assert(cnt(buf) == 2); constexpr int len(const char (&a)[9]) { char l[] = "abc"; l[1] = a[0]; return l[1] == 'b' ? sizeof(l) : 0; } static_assert(len(buf) == 4);
int main() { printf("%d %d %s\n", cnt("tt"), len(buf), b2); return 0; }
