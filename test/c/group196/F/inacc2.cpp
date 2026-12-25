struct D { private: D(); };
struct E { D d; };
struct B : D { };
void f() { E e; }
void g() { B b; }
struct C { private: C(const C &); public: C(); };
struct G { C c; };
void h() { G g; G k = g; }
struct A { private: A &operator=(const A &); public: A(); };
struct H { A c; };
void i() { H g, k; g = k; }
struct Z { private: ~Z(); };
struct K { Z z; K(); };
void j() { K k; }
