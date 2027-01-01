// ... in functions, templates, cases and bounds, and pointers compared (1.6.196)
extern "C" int printf(const char *, ...);
constexpr char tag[] = "GET"; constexpr const char *names[] = {"zero", "one", "two"}; constexpr const char *nul = nullptr; constexpr int grid[2][3] = {{1, 2, 3}, {4, 5, 6}};
constexpr bool eq(const char *a, const char *b) { while (*a && *a == *b) { ++a; ++b; } return *a == *b; }
constexpr unsigned hash(const char *s) { unsigned h = 5381; for (; *s; ++s) h = h * 33 + (unsigned char)*s; return h; }
constexpr const char *skip(const char *s, int n) { return n ? skip(s + 1, n - 1) : s; }
constexpr int count(char c) { char buf[] = "banana"; int n = 0; for (int i = 0; buf[i]; i++) n += buf[i] == c; return n; }
static_assert(eq(tag, "GET")); static_assert(!eq(tag, "PUT")); static_assert(eq(names[1], "one")); static_assert(names[2][1] == 'w'); static_assert(nul == nullptr); static_assert(!nul);
static_assert(grid[1][2] == 6); static_assert(*(grid[0] + 1) == 2); static_assert(*skip(tag, 2) == 'T'); static_assert(count('a') == 3);
struct Name { const char *s; int n; constexpr Name(const char *p) : s(p), n(0) { while (p[n]) ++n; } constexpr char at(int i) const { return s[i]; } }; constexpr Name nm("path"); static_assert(nm.n == 4); static_assert(nm.at(1) == 'a'); static_assert(nm.s[3] == 'h');
template <char C> struct Ch { static constexpr int v = C; }; enum { E0 = tag[0], E1 = names[0][0] };
template <class T, int N> constexpr int size(T (&)[N]) { return N; }
int sw(const char *s) { switch (hash(s)) { case hash("alpha"): return 1; case hash(tag): return 2; default: return 0; } }
constexpr const int *pg = &grid[1][0]; static_assert(pg[1] == 5); static_assert(*pg == 4); constexpr char pad[8] = "ab"; static_assert(pad[1] == 'b' && pad[7] == 0); constexpr char16_t u16[] = u"xy"; static_assert(u16[1] == u'y');
constexpr char hi[] = "\xff"; static_assert(hi[0] == '\xff'); static_assert(tag + 3 == &tag[3]); static_assert(*(tag + 3) == '\0');
int main() { char a[tag[0] - 'A']; int b[names[1][2] - 'd' + 1]; printf("%d %d %d %d %d\n", (int)sizeof a, (int)(sizeof b / sizeof(int)), Ch<tag[1]>::v, (int)E0, (int)E1); printf("%d %d %d %d\n", sw("alpha"), sw("GET"), sw("x"), size(tag)); printf("%s %s %d %d %s\n", names[2], nm.s, pg[2], *pg, skip(names[0], 1)); }
