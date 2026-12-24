// attributes in ordinary C++20: nodiscard with reasons, no_unique_address, likely, alignas, fallthrough, carries over templates
extern "C" int printf(const char *, ...);
struct Empty {}; struct alignas(32) Wide { float f[4]; };
template <class A, class B> struct Pair { [[no_unique_address]] A a; [[no_unique_address]] B b; };
template <class D = Empty> class [[nodiscard("handle leaks")]] Handle { int fd_ = -1; [[no_unique_address]] D d_; public: constexpr Handle() = default; constexpr explicit Handle(int f) : fd_(f) {} [[nodiscard]] constexpr int get() const noexcept { return fd_; } [[maybe_unused]] void reset() { fd_ = -1; } };
enum class [[nodiscard]] Err : unsigned char { ok, bad [[maybe_unused]], worse [[deprecated("use bad")]] };
[[nodiscard]] constexpr Err parse(const char *s, int &out) { int v = 0; if (!*s) [[unlikely]] return Err::bad; for (; *s; ++s) { if (*s >= '0' && *s <= '9') [[likely]] v = v * 10 + (*s - '0'); else return Err::bad; } out = v; return Err::ok; }
[[gnu::always_inline]] inline int twice(int x) { return x * 2; }
[[gnu::noinline, gnu::cold]] static void complain(const char *s) { printf("bad: %s\n", s); }
[[noreturn]] void die(); void die() { __builtin_trap(); }
int kind(int c) { switch (c) { case 0: [[fallthrough]]; case 1: return 1; [[likely]] case 2: return 2; default: break; } return 0; }
template <class T> [[nodiscard]] constexpr T clampv([[maybe_unused]] T lo, T v, [[maybe_unused]] T hi) { if constexpr (sizeof(T) > 1) return v < lo ? lo : v > hi ? hi : v; else return v; }
struct [[gnu::packed]] Pk { char c; int i; }; static_assert(sizeof(Pk) == 5 && alignof(Pk) == 1);
struct Bits { unsigned a : 3 = 5; unsigned : 0; [[maybe_unused]] unsigned b : 7 = 9; };
int main() {
  static_assert(sizeof(Pair<Empty, int>) == sizeof(int)); static_assert(alignof(Wide) == 32 && sizeof(Pair<Wide, char>) == 64); static_assert(sizeof(Handle<>) == sizeof(int));
  int v = 0; for (const char *s : (const char *[]){"42", "4x", ""}) if (Err e = parse(s, v); e != Err::ok) complain(s); else printf("%d\n", v);
  Handle<> h{7}; Handle<> const g; printf("%d %d %d\n", h.get(), g.get(), twice(21)); h.reset(); if (h.get() > 0) die();
  for (int i = 0; i < 4; ++i) printf("%d", kind(i)); printf("\n"); [[maybe_unused]] auto unused = clampv(1, 5, 3); printf("%d %d\n", clampv(1, 5, 3), clampv('a', 'z', 'b'));
  Bits b; printf("%d %d\n", b.a, b.b); alignas(64) char buf[3] = "ab"; printf("%d %s\n", (int)((unsigned long)buf % 64), buf);
}
