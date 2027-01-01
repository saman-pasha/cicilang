#include <cstring>
struct A { int a; virtual ~A() {} }; struct B : A { int b; }; struct H { B m; B n[2]; H() : m(), n() {} };
int main() { H h; memset(&h, 0, 4); B b; memset(&b, 0, 4); return 0; }
