#include <cstring>
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; void take(const B &) {}
int main() { take(B()); B b; B *r = new B[2](); delete[] r; memset(&b, 0, 4); return 0; }
