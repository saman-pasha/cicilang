#include <type_traits>
template <class T> struct Lim { static constexpr bool is = std::is_integral_v<T>; static constexpr T top = is ? T(~T{}) : T{}; }; static_assert(Lim<unsigned char>::top == 255); int main() { return 0; }
