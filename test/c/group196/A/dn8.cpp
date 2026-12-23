// another kind of symbol at the file scope and in a namespace, and an enumerator after it (1.6.24, 1.6.28, 1.6.202)
int a; enum { a, a2 };
enum { b }; int b;
int c(); typedef int c;
extern "C" { int d; } int d();
namespace n { int t(); } namespace n { int t; }
template <class T> T u(T); int u;
struct v { int k; } w; struct v { int k; } x;
