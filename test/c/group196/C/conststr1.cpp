// strings, arrays and pointers of static storage and of a block in constant expressions (1.6.196)
constexpr char arr[] = "abc"; static_assert(arr[1] == 'b', "a");
constexpr const char *q = "abcd"; static_assert(__builtin_strlen(q) == 4, "b"); static_assert(q[2] == 'c', "c"); static_assert(*q == 'a', "d");
constexpr int len(const char *s) { int n = 0; while (*s++) n++; return n; }
static_assert(len("hello") == 5, "e"); static_assert(len(q) == 4, "f"); static_assert(len(arr) == 3, "g");
constexpr int tab[] = {1, 2, 3}; static_assert(tab[2] == 3, "h"); constexpr const int *tp = tab + 1; static_assert(*tp == 2, "i"); static_assert(tp[1] == 3, "i2");
constexpr wchar_t w[] = L"xy"; static_assert(w[1] == L'y', "j");
constexpr char arr2[2][4] = {"ab", "cd"}; static_assert(arr2[1][0] == 'c', "k");
static_assert(sizeof(arr) == 4, "l"); static_assert("lit"[1] == 'i', "m");
struct S { const char *n; int k; }; constexpr S st[] = {{"one", 1}, {"three", 3}}; static_assert(st[1].n[0] == 't', "n"); static_assert(len(st[1].n) == 5, "o");
int main() { constexpr char loc[] = "zz"; static_assert(loc[0] == 'z', "p"); constexpr const char *lq = "yy"; static_assert(lq[1] == 'y', "q"); static constexpr char sl[] = "k"; static_assert(sl[0] == 'k', "r"); int a[arr[0] - 'a' + 2]; return sizeof(a) / sizeof(int) - 2; }
