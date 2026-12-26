namespace n0 {
struct A { int x; };
struct B : A { using A::y; };
}
namespace n1 {
struct A { int x; };
struct B { using A::x; };
}
namespace n2 {
struct Z { int q; };
struct A : Z { int x; };
struct B : A { using A::q; using Z::q; using A::w; };
}
namespace n3 {
struct A { int x; };
struct C { int x; };
struct B : A { using C::x; using C::C; using D::x; };
}
namespace n4 {
struct A { int x; };
struct B : A { using A::x; int x; };
struct C : A { using A::x; using A::x; };
}
int main() { }
