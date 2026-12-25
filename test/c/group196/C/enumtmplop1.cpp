// 1.6.214: the program's operator templates over a type parameter take an enumeration's values, scoped and not
extern "C" int printf(const char *, ...);
enum class P : unsigned char { none = 0, r = 4, w = 2, x = 1, rw = r | w }; enum Old { A = 1, B = 2, C = 4 }; enum class Other { o = 8 };
template <class E> inline constexpr bool flags = false; template <> inline constexpr bool flags<P> = true; template <> inline constexpr bool flags<Old> = true; template <class E> concept Flags = flags<E>;
template <Flags E> constexpr E operator|(E a, E b) { using U = __underlying_type(E); return E(U(a) | U(b)); } template <Flags E> constexpr E operator&(E a, E b) { using U = __underlying_type(E); return E(U(a) & U(b)); }
template <Flags E> constexpr E operator~(E a) { using U = __underlying_type(E); return E(U(~U(a))); } template <Flags E> constexpr E &operator|=(E &a, E b) { return a = a | b; } template <Flags E> constexpr bool any(E e) { return e != E{}; }
template <class E> requires Flags<E> int operator+(E a, int k) { return 100 * int(a) + k; } int name(P) { return 1; } int name(Old) { return 2; } int name(int) { return 3; }
static_assert((P::r | P::w) == P::rw && !any(P::r & P::w) && (~P::rw & P::x) == P::x);
int main() { P p{}; p |= P::w; p |= P::x; const P k = P::r; printf("%d %d %d\n", int(p), int(p | k), name(p | k)); Old o = A | B; o |= C; printf("%d %d %d\n", o, name(A | B), name(o & C)); printf("%d %d\n", P::w + 5, B + 6); printf("%d\n", int(Other::o) | 1); }
