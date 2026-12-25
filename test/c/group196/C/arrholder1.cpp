// 1.6.214: a class that keeps the address of an array given by reference, a literal's and a local's
extern "C" int printf(const char *, ...); using size = decltype(sizeof 0);
class str { const char *p; size n; public: template <size N> constexpr str(const char (&s)[N]) : p(s), n(N - 1) {} constexpr char operator[](size i) const { return i < n ? p[i] : '\0'; } constexpr size size_() const { return n; } };
constexpr unsigned count(str s, char c) { unsigned r = 0; for (size i = 0; i < s.size_(); ++i) r += s[i] == c; return r; } static_assert(count("hello", 'l') == 2);
template <class T> struct span { T *b; size n; template <size N> span(T (&a)[N]) : b(a), n(N) {} };
int sum(span<const int> s) { int t = 0; for (size i = 0; i < s.n; ++i) t += s.b[i]; return t; }
int main() { const int a[] = {1, 2, 3}; int m[2] = {4, 5}; span<int> s(m); s.b[1] = 6; printf("%d %d %u %c\n", sum(a), m[1], count("banana", 'a'), str("xyz")[1]); }
