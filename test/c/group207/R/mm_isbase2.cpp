#include <new>
struct D { int k; ~D() {} }; struct B { int k; ~B() {} }; struct C : D { }; typedef int I;
namespace n { struct Q { ~Q() {} }; }
int main() { alignas(8) char buf[64]; C *p = new (buf) C; p->D::~D(); n::Q *q = (n::Q *)buf; q->n::Q::~Q(); B b; b.B::~B(); new (&b) B; I i = 3; i.I::~I(); return 0; }
