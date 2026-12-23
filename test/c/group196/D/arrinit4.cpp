// the arrays that C++ takes: string literals, lists, a template's (1.6.196)
#include <cstdio>
char a[] = "ab"; const char b[3] = "ab"; wchar_t w[] = L"ab"; char16_t c[] = u"ab"; char32_t d[] = U"ab"; unsigned char e[] = "xy"; signed char f[4] = "xy";
const char *g[] = { "a", "b" }; int h[2] = { 1, 2 }; int i[2]{ 3 }; const char j[] = { "br" };
template <class T> struct S { T v[2] = { 1, 2 }; T k[2] = {}; };
struct P { int x; P(int a) : x(a) {} }; P ps[2] = { 1, 2 };
template <int N> int cnt(const char (&s)[N]) { char t[N] = {}; return N + t[0]; }
int main() { S<int> s; const char k[] = "local"; const char (&r)[6] = k; auto q = "zz"; static const char z[] = "stat";
  std::printf("%zu %zu %zu %zu %zu %d %d %d %s %s %s %d\n", sizeof a, sizeof w, sizeof c, sizeof d, sizeof f, h[1], i[0], s.v[1], r, q, z, ps[1].x + cnt("abc")); return j[0] - 'b' + b[0] - 'a' + e[2] + g[0][0] - 'a'; }
