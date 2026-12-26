#include <cstdio>
#include <string>
enum class A; enum class A; enum class B : char; enum C : short; enum C : short;
namespace n { enum class D : unsigned long long; struct K { D d; B b; C c; std::string f(A); }; enum class F; enum class F { x, y = 5 }; }
int f(A) { return 1; } int f(B) { return 2; } int f(C) { return 3; } int f(n::D) { return 4; } int f(int) { return 5; }
template <class T> int z(T t) { return sizeof(t); }
int main() { A a{3}; B b = static_cast<B>(65); C c{7}; n::D d{9}; n::F g = n::F::y;
  printf("%d%d%d%d %d %d %d %d %zu %d %d\n", f(a), f(b), f(c), f(d), z(a), z(b), z(c), z(d), sizeof(n::K) > 0 ? sizeof(d) : 0, (int)g, (int)a + c); }
