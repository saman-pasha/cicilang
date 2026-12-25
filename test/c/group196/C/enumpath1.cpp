// 1.6.214: an enumerator named through its class's enumeration in another's value
struct K { enum class E { x = 3, y }; enum F { p = 5, q }; struct I { enum G { g = 9 }; }; }; namespace n { struct L { enum M { m = 4 }; }; enum class N { a = 2, b }; }
enum { l = (int)K::E::y, k = K::F::q, i = K::I::G::g, j = n::L::M::m, o = K::q, r = static_cast<int>(n::N::b) }; int a[K::F::q], b[n::L::M::m]; enum class Z { z = K::F::p };
template <class T> struct U { enum { v = T::F::q }; static constexpr int w = T::F::p; }; int main() { switch (k) { case K::F::q: break; } return l + k + i + j + o + r - (4 + 6 + 9 + 4 + 6 + 3) + (int)sizeof a / 4 - 6 + (int)sizeof b / 4 - 4 + (int)Z::z - 5 + U<K>::v - 6 + U<K>::w - 5; }
