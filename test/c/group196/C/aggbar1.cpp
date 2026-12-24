/* cicilang 1.6.214: braces for a class with a data member or a base that is not public, which is no aggregate */
struct B { int a; private: int b; };
struct N { int n; }; struct A : private N { int k; };
struct L { protected: int a; public: int b; };
class C { int a, b; };
B b1{1, 2};
B b2 = {1};
A a1{{1}, 2};
L l1{1, 2};
C c1{1, 2};
C c2 = {};
B b3{};
void f() { B x{1, 2}; C y = {3, 4}; B z{}; const B w{}; (void)x; (void)y; (void)z; (void)w; }
