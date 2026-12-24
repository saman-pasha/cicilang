// concepts, requires, spaceship, designated initializers, consteval, ranges-like algorithms with projections
extern "C" int printf(const char *, ...);
namespace std { struct strong_ordering { signed char v; static const strong_ordering less, equal, greater; friend constexpr bool operator<(strong_ordering a, int) { return a.v < 0; } friend constexpr bool operator>(strong_ordering a, int) { return a.v > 0; } friend constexpr bool operator==(strong_ordering a, int) { return a.v == 0; } friend constexpr bool operator<=(strong_ordering a, int) { return a.v <= 0; } friend constexpr bool operator>=(strong_ordering a, int) { return a.v >= 0; } friend constexpr bool operator!=(strong_ordering a, int) { return a.v != 0; } }; inline constexpr strong_ordering strong_ordering::less{-1}, strong_ordering::equal{0}, strong_ordering::greater{1}; }
template <class T, class U> inline constexpr bool same = false; template <class T> inline constexpr bool same<T, T> = true; template <class T, class U> concept SameAs = same<T, U> && same<U, T>;
template <class T> concept Ordered = requires(const T &a, const T &b) { { a < b } -> SameAs<bool>; { a == b } -> SameAs<bool>; };
template <class I> concept Iter = requires(I i) { *i; ++i; { i != i } -> SameAs<bool>; };
struct Id { constexpr auto &&operator()(auto &&x) const noexcept { return static_cast<decltype(x) &&>(x); } };
template <Iter I, class P = Id> requires Ordered<int> constexpr I max_by(I b, I e, P p = {}) { I m = b; for (; b != e; ++b) if (p(*m) < p(*b)) m = b; return m; }
struct Version { int major = 0, minor = 0, patch = 0; constexpr std::strong_ordering operator<=>(const Version &o) const { if (major != o.major) return major < o.major ? std::strong_ordering::less : std::strong_ordering::greater; if (minor != o.minor) return minor < o.minor ? std::strong_ordering::less : std::strong_ordering::greater; return patch < o.patch ? std::strong_ordering::less : patch > o.patch ? std::strong_ordering::greater : std::strong_ordering::equal; } constexpr bool operator==(const Version &) const = default; };
static_assert(Version{1, 2, 3} < Version{1, 3}); static_assert(Version{.major = 2} >= Version{.major = 1, .patch = 9}); static_assert(Version{1} != Version{1, 0, 1});
consteval int fact(int n) { return n < 2 ? 1 : n * fact(n - 1); }
template <int N> struct Str { char s[N]; consteval Str(const char (&t)[N]) { for (int i = 0; i < N; i++) s[i] = t[i]; } constexpr int size() const { return N - 1; } };
template <Str S> constexpr int len = S.size(); template <Str S> void hello() { printf("<%s:%d>\n", S.s, len<S>); }
template <class T> requires (sizeof(T) == 4) constexpr const char *width(T) { return "four"; } template <class T> constexpr const char *width(T) { return "other"; }
struct Emp { const char *name; int age; double pay() const { return age * 10.5; } };
int main() {
  Emp es[] = {{"ann", 31}, {.name = "bob", .age = 45}, {"cy", 27}};
  printf("%s %s %s\n", max_by(es, es + 3, [](const Emp &e) { return e.age; })->name, max_by(es, es + 3, [](const Emp &e) { return -e.pay(); })->name, max_by(es, es + 3, [](auto &e) { return e.name[0]; })->name);
  constexpr int f = fact(6); hello<"concept">(); hello<"">(); printf("%d %s %s\n", f, width(1), width('c'));
  Version a{1, 4, 2}, b{1, 4, 0}; printf("%d%d%d%d\n", a > b, a <= b, a == b, (a <=> b) > 0);
}
