// an array of char of a constant struct that a string literal fills, read in a constant (1.6.214): the literal's address was read, and the count was wrong with no word
extern "C" int printf(const char *, ...);
struct E { int v; char s[3]; };
constexpr E tab[] = {{4, "IV"}, {1, "I"}}; constexpr E one{4, "IV"};
constexpr int cnt(const E &e) { int n = 0; for (char ch : e.s) n += ch != 0; return n; }
constexpr int sum(const E &e) { int n = 0; for (int i = 0; i < 3; ++i) n = n * 100 + e.s[i]; return n; }
constexpr int all() { int n = 0; for (const auto &e : tab) for (char ch : e.s) n = n * 10 + (ch != 0); return n; }
struct T { char c[17]{}; unsigned long n = 0; constexpr T &operator+=(char x) { c[n++] = x; return *this; } constexpr unsigned long len() const { return n; } };
constexpr struct { int v; char s[3]; } rom[] = {{4, "IV"}, {1, "I"}};
constexpr T r(int v) { T t; for (const auto &[k, s] : rom) for (; v >= k; v -= k) for (char ch : s) if (ch) t += ch; return t; }
struct W { const char *p; unsigned char u[4]; }; constexpr W w{"ab", "xyz"};
constexpr int wn() { int n = 0; for (int i = 0; w.p[i]; ++i) n += w.p[i]; for (unsigned char c : w.u) n += c; return n; }
static_assert(cnt(one) == 2); static_assert(cnt(tab[1]) == 1); static_assert(sum(tab[1]) == 730000); static_assert(all() == 110100);
static_assert(r(4).len() * 100 + r(3).len() == 203); static_assert(wn() == 97 + 98 + 120 + 121 + 122);
constexpr int k1 = sum(one), k2 = all(), k3 = wn(); constexpr T t9 = r(9);
int main() { printf("%d %d %d %s\n", k1, k2, k3, t9.c); }
