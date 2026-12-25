// flags by operators over scoped enumerations, tables of names, a switch over hashes
extern "C" int printf(const char *, ...); using u32 = unsigned; using size = decltype(sizeof 0);
struct Str { const char *p; size n; constexpr Str(const char *s) : p(s), n(0) { while (s[n]) ++n; } constexpr Str(const char *s, size k) : p(s), n(k) {} constexpr bool operator==(const Str &o) const { if (n != o.n) return false; for (size i = 0; i < n; ++i) if (p[i] != o.p[i]) return false; return true; } constexpr char operator[](size i) const { return p[i]; } };
constexpr u32 hash(Str s) { u32 h = 2166136261u; for (size i = 0; i < s.n; ++i) h = (h ^ static_cast<unsigned char>(s[i])) * 16777619u; return h; }
consteval u32 operator""_h(const char *s, size n) { return hash({s, n}); }
enum class Perm : unsigned char { none = 0, r = 4, w = 2, x = 1, rw = r | w, all = rw | x };
template <class E> inline constexpr bool is_flags = false; template <> inline constexpr bool is_flags<Perm> = true;
template <class E> concept Flags = is_flags<E> && __is_enum(E);
template <Flags E> constexpr E operator|(E a, E b) { using U = __underlying_type(E); return E(U(a) | U(b)); } template <Flags E> constexpr E operator&(E a, E b) { using U = __underlying_type(E); return static_cast<E>(static_cast<U>(a) & static_cast<U>(b)); }
template <Flags E> constexpr E operator~(E a) { using U = __underlying_type(E); return E(U(~U(a))); } template <Flags E> constexpr E &operator|=(E &a, E b) { return a = a | b; } template <Flags E> constexpr bool any(E e) { return e != E{}; }
static_assert((Perm::r | Perm::w) == Perm::rw && !any(Perm::r & Perm::w) && (~Perm::rw & Perm::all) == Perm::x);
struct Names { Perm p; char c; }; constexpr Names names[]{{Perm::r, 'r'}, {Perm::w, 'w'}, {Perm::x, 'x'}};
template <size N> struct Text { char b[N + 1]{}; constexpr const char *c() const { return b; } }; constexpr Text<3> show(Perm p) { Text<3> t; int i = 0; for (auto [q, c] : names) t.b[i++] = any(p & q) ? c : '-'; return t; }
static_assert(Str(show(Perm::all).b) == "rwx"); constexpr auto rx = show(Perm::r | Perm::x);
int cmd(Str s, int a, int b) { switch (hash(s)) { case "add"_h: return a + b; case "sub"_h: return a - b; case "mul"_h: { int r = 1; r *= a; return r * b; } case "div"_h: if (b) return a / b; [[fallthrough]]; default: return -1; } }
struct Date { int y : 12, m : 4; unsigned d : 5; friend constexpr bool operator==(const Date &, const Date &) = default; constexpr bool operator>(const Date &o) const { return y != o.y ? y > o.y : m != o.m ? m > o.m : d > o.d; } };
constexpr bool leap(int y) { return y % 4 == 0 && (y % 100 || y % 400 == 0); } constexpr int mdays(int y, int m) { constexpr signed char t[] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}; return t[m - 1] + (m == 2 && leap(y)); }
constexpr Date next(Date d) { if (int(d.d) < mdays(d.y, d.m)) return {d.y, d.m, d.d + 1u}; if (d.m < 7 || d.m < 12) return Date{.y = d.y, .m = d.m + 1, .d = 1}; return {d.y + 1, 1, 1}; }
enum class Day { mon, tue, wed, thu, fri, sat, sun }; constexpr Day &operator++(Day &d) { return d = d == Day::sun ? Day::mon : static_cast<Day>(int(d) + 1); } constexpr Day operator++(Day &d, int) { Day r = d; ++d; return r; } constexpr const char *const dn[] = {"mon", "tue", "wed", "thu", "fri", "sat", "sun"};
int main() { Perm p{}; p |= Perm::w; p |= Perm::x; printf("%s %s %s %d\n", show(p).c(), rx.c(), show(~p & Perm::all).c(), int(p)); printf("%d %d %d %d %d\n", cmd("add", 5, 3), cmd("sub", 5, 3), cmd("mul", 5, 3), cmd("div", 5, 0), cmd({"divx", 3}, 6, 3)); Date d{2024, 2, 28}; Day w = Day::wed; for (int i = 0; i < 3; ++i, w++) { printf("%d-%d-%u %s\n", d.y, d.m, d.d, dn[int(w)]); d = next(d); } printf("%d %d %zu\n", next({1999, 12, 31}) == Date{2000, 1, 1}, d > Date{2024, 2, 29}, sizeof(Date)); }
