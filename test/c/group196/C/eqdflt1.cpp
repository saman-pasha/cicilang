extern "C" int printf(const char *, ...);
struct A { unsigned long w_[1] = {}; constexpr explicit A(unsigned long v) : w_{v} {} bool operator==(const A &) const = default; };
struct B { unsigned long w_[2] = {}; constexpr explicit B(unsigned long v) : w_{v} {} bool operator==(const B &) const = default; };
template <unsigned N> struct C { unsigned long w_[N] = {}; constexpr explicit C(unsigned long v) : w_{v} {} bool operator==(const C &) const = default; };
template <unsigned N> struct D { static constexpr unsigned W = (N + 63) / 64; unsigned long w_[W] = {}; constexpr explicit D(unsigned long v) : w_{v} {} bool operator==(const D &) const = default; };
struct E { static constexpr unsigned W = 1; unsigned long w_[W] = {}; constexpr explicit E(unsigned long v) : w_{v} {} bool operator==(const E &) const = default; };
template <unsigned N> struct F { static constexpr unsigned W = (N + 63) / 64; unsigned long w_[W] = {}; constexpr explicit F(unsigned long v) : w_{v} {} };
int main() { printf("%d %d %d %d %d\n", A(9) == A(9), B(9) == B(9), C<1>(9) == C<1>(9), D<8>(9) == D<8>(9), E(9) == E(9)); printf("%lu %lu\n", D<8>(9).w_[0], F<8>(9).w_[0]); }
