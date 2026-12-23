#include <cstddef>
#include <cstdio>
#include <type_traits>
#include <typeinfo>
int f(long double) { return 1; } int f(std::max_align_t) { return 2; } template <class T> struct Al { alignas(std::max_align_t) unsigned char b[sizeof(T)]; };
int main() { std::max_align_t m{}; std::printf("%d %d %d %d %d %s\n", (int)sizeof(std::max_align_t), (int)alignof(max_align_t), (int)std::is_class<std::max_align_t>::value, f(m), (int)sizeof(Al<char>), typeid(m).name()); }
