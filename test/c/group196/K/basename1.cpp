// an inaccessible base's word names a base as its scope writes it (1.6.214)
namespace e4 { struct E { int a; }; struct Y : E { }; struct X : E, Y { int b; }; }
struct E1 { int a; }; struct Y1 : E1 { }; struct X1 : E1, Y1 { int b; };
int f(e4::X &x, X1 &y) { return x.b + y.b; }
