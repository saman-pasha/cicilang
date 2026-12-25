// 1.6.214: a static member's initializer has no object
struct A { int x = 2; static int x2, x3, x4; int g(); };
int A::x2 = x + 100;
int A::x3 = g();
int A::x4 = this->x;
namespace n { struct B { int y; static int z; }; int B::z = y; }
