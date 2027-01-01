namespace std { struct strong_ordering { signed char v; static const strong_ordering less, equal, greater; friend constexpr bool operator<(strong_ordering a, int) { return a.v < 0; } friend constexpr bool operator>=(strong_ordering a, int) { return a.v >= 0; } }; inline constexpr strong_ordering strong_ordering::less{-1}; inline constexpr strong_ordering strong_ordering::equal{0}; inline constexpr strong_ordering strong_ordering::greater{1}; }
struct V { int a = 0, b = 0; constexpr std::strong_ordering operator<=>(const V &o) const { if (a != o.a) return a < o.a ? std::strong_ordering::less : std::strong_ordering::greater; return std::strong_ordering::equal; } constexpr bool operator==(const V &) const = default; };
static_assert(V{1, 2} < V{2});
static_assert(V{.a = 2} >= V{.a = 1, .b = 9});
static_assert(V{1} != V{1, 1});
static_assert(V{1} == V{1, 0});
int main() {}
