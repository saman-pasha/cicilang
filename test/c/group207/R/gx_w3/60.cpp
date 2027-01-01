#include <cstring>
#include <new>
struct A { int a; virtual ~A() {} }; struct B : A { int b; };
int main() { B b; alignas(B) char buf[sizeof(B)]; B *q = new (buf) B(); q->~B(); memset(&b, 0, 4); return 0; }
