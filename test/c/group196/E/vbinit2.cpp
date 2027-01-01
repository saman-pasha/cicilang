extern "C" int printf(const char *, ...);
struct Base { int z; int f() { return 1; } };
namespace a { struct Base { int b = 4; int f() { return 2; } virtual int v() { return 3; } }; struct D : Base { int b = 5; int f() { return Base::f() + 10; } int v() { return 9; } int g() { return this->Base::v() + Base::b; } }; struct E : D { int h() { return Base::b; } }; }
int main() { a::D d; a::E e; a::D *p = &d; printf("%d %d %d %d %d %d\n", d.f(), d.g(), d.Base::f(), p->Base::v(), d.Base::b, e.h()); d.Base::b = 7; printf("%d\n", p->Base::b); }
