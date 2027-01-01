#include <cstring>
struct A { int a; virtual ~A() {} }; struct B : A { int b; };
int main() { B b; memset(&b, 0, 4); return 0; }
