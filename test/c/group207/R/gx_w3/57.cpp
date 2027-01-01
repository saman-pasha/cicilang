#include <cstring>
struct A { int a; virtual ~A() {} }; struct B : A { int b; };
int main() { B c{}; const B &d = B(); B b;
 memset(&b, 0, 4); return 0; }
