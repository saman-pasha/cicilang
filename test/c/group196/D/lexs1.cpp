#include <vector>
namespace a { namespace b { struct Q { int k; }; } }
template <class T, int N> struct V { T v[N]; };
class C : public a::b::Q { public: C() : x(1) {} int f() const { return x; } private: int x = 3; };
enum class E : int { A, B };
int main() { C c; V<int, 3> v; auto l = [&c](int a) -> int { return a + c.f(); }; a::b::Q q{1}; int z = (l(3) + v.v[0] @ 2); return z; }
