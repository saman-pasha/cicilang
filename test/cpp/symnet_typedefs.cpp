// a class's, a namespace's and a file's typedef and alias of a function type and of an array type as a parameter, and a declaration by the typedef before a definition by the pointer (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
struct K { typedef int fn_t(int); typedef int arr_t[2]; using uf = void(long); int m(fn_t, arr_t, uf); static int s(fn_t *, uf); };
namespace n { typedef int nf_t(int); using na_t = char[4]; int g(nf_t, na_t); struct Q { int q(nf_t, na_t) const; }; }
using uf_t = int(int); using ua_t = int[3];
int h(uf_t, ua_t, K::fn_t, n::nf_t, K::arr_t);
template<class T> struct W { typedef T wf_t(T); int w(wf_t, T[2]); };
template<class T> int tf(T) { return 0; }
int inc(int);
int td(K::fn_t, n::nf_t, K::arr_t);
int td(int (*a)(int), int (*b)(int), int *c) { return a(1) + b(2) + c[1]; }
int main() { K k; n::Q q; W<int> w; int a[3]; char c[4]; return td(inc, inc, a) + k.m(inc, a, nullptr) + K::s(inc, nullptr) + n::g(inc, c) + q.q(inc, c) + h(inc, a, inc, inc, a) + w.w(inc, a) + tf<int(int)>(inc) + tf<int[3]>(a); }
