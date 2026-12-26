class A { int x; void m(); protected: int z; public: typedef int T; enum E { e1 };
struct In {};
static int s; template <class U> void t(U); int k; };
struct B : A { using A::x; using A::m; using A::z; using A::T; using A::e1; using A::E; using A::In; using A::s; using A::t; using A::A; using A::k; };
int main() { }
