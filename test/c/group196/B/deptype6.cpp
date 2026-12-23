struct [[deprecated]] A { int a; };
enum E { e1 [[deprecated]], e2 };
enum [[deprecated]] F { f1 };
using T [[deprecated]] = int;
struct B { [[deprecated]] B(int) {} };
namespace [[deprecated]] N { int x; }
int main() { A a{1}; T t = 2; B b(1); return a.a + e1 + f1 + t + N::x; }
