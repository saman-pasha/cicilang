extern "C" [[nodiscard]] int f();
extern "C" [[gnu::cold]] int ec;
[[nodiscard]] extern "C" int f2();
extern "C" { [[nodiscard]] int f3(); }
alignas(8) [[gnu::cold]] int al;
[[gnu::cold]] alignas(8) int al2;
alignas(8) [[maybe_unused]] static int al3;
[[maybe_unused]] alignas(8) int al4;
static [[maybe_unused]] int al5;
struct alignas(8) [[gnu::cold]] S {}; struct [[gnu::cold]] alignas(8) S2 {};
