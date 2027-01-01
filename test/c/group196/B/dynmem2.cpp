// the desugaring's own zero of an array's elements is no written memset (1.6.214)
#include <cstring>
struct Dv { int a; virtual void f(); };
void Dv::f() {}
int main() { Dv da[3]; Dv *p = da; memset(p, 0, 4); return 0; }
