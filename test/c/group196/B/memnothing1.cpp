struct A { int; const int; struct C { int x; }; int a; };
class D { long; public: int; enum { e1 }; };
struct B { typedef int; int a; const; unsigned long; void (*f)(int); int : 3; };
struct S { union { int a; private: int b; }; };
struct T { struct { int q; protected: int r, s; }; class { int t; }; union { class { public: int v; }; }; };
int main() { A a; a.a = 0; return a.a; }
