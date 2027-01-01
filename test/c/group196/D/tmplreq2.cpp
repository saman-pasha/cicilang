// ... over the library's traits
#include <type_traits>
template <class T> void a(T) { static_assert(std::is_integral<T>::value, "i"); static_assert(std::is_same_v<T, int>); static_assert(std::is_same<T, int>{}, "s"); static_assert(std::is_same<T, int>(), "s"); static_assert(!std::is_floating_point_v<T> && sizeof(T) < 4); }
void f() { a(1.5); }
static_assert(std::is_same_v<int, long>, "no"); static_assert(std::is_void<int>::value);
