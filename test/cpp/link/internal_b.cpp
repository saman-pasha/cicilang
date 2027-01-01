// the second unit of internal_a.cpp: the same names, its own objects and functions
static int s = 2;
static int arr[2] = {20, 21};
static int fn() { return 200; }
namespace n { static int ns = 2000; }
namespace { template<class U> int at(U) { return 20000; } }
template<class U> static int sf(U) { return 200000; }
struct C { static int m; static int f() { return 5; } };
template<int *P> struct T { static int get() { return *P; } };
template<int &R> int rf() { return R; }
template<int (*F)()> int cf() { return F(); }
namespace n { static int nf() { return 2000000; } int nb() { return cf<nf>(); } }
int b() { return n::nb() + T<&s>::get() + T<arr>::get() + rf<s>() + cf<fn>() + T<&n::ns>::get() + at(1) + T<&C::m>::get() + cf<C::f>() + sf(1); }
