#include <cstdio>
// a class template and a function template that are deprecated, a namespace that is, a deprecated alias template
template <class T> struct [[deprecated("use W")]] V { T x; };
template <class T> [[deprecated("use g")]] int tf(T t) { return (int)t; }
namespace [[deprecated("old ns")]] on { int v = 1; typedef int T; int fn(); }
template <class T> using VA [[deprecated("alias")]] = T *;
int a = on::v; on::T b = on::fn();
VA<int> pa = nullptr;
V<int> v0; V<const char *> v1; V<V<int>> v2;
int main() { V<int> *p = &v0; return p->x; }
int on::fn() { return 2; }
using namespace on;
