#include <type_traits>
template <class T> struct Lim { static constexpr bool is = std::is_integral_v<T>; static constexpr int bits = sizeof(T) * 8; static constexpr int k = is ? 1 : 2; }; static_assert(Lim<short>::bits == 16 && !Lim<float>::is && Lim<int>::k == 1); int main() { return 0; }
