template <class T> int same(const T &a, const T &b) { return sizeof(T); }
int main() { int a[3] = {}, b[4] = {}; return same(a, b); }
int two() { return same("ab", "abc"); }
typedef int I;
template <class T> struct Box { T v; };
template <class T> int pr(const T &a, const T &b) { return 1; }
int ok(Box<int> &x) { int a[3] = {}; I b[3] = {}; const int c[3] = {}; char d[3] = {}; const char *s = "a"; return pr(a, b) + pr(a, c) + pr("ab", d) + pr(x, x) + pr(s, s); }
int bad() { int a[3] = {}; return pr(a, 1); }
int bad1() { int a[3] = {}; return pr(a, &a[0]); }
int bad3() { int a[3] = {}; return pr(2, a); }
int bad2() { const char *s = "a"; return pr("a", s); }
