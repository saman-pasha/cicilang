// A TEMPLATE'S INSTANCE OVER A NAME OF INTERNAL LINKAGE IS ITS UNIT'S OWN (1.6.165): each of the two units has a static object, a
// static array, a static function, a namespace's static object and an unnamed namespace's function template of the other unit's
// names, and the instances over them are each unit's, clang++'s `L_ZL' in their symbols; a static data member and a static member
// function, of external linkage, are one in the program by clang++'s symbols, two classes' members of one name two instances.
// A STATIC FUNCTION TEMPLATE OF ONE NAME IS EACH FILE'S OWN IN ONE COMMAND TOO: the second file ran the first file's body, as the
// memos of a name's candidates were the process's and not the run's
#include <stdio.h>
static int s = 1;
static int arr[2] = {10, 11};
static int fn() { return 100; }
namespace n { static int ns = 1000; }
namespace { template<class U> int at(U) { return 10000; } }
template<class U> static int sf(U) { return 100000; }
struct C { static int m; static int f() { return 5; } };
int C::m = 7;
struct D { static int m; };
int D::m = 8;
template<int *P> struct T { static int get() { return *P; } };
template<int &R> int rf() { return R; }
template<int (*F)()> int cf() { return F(); }
namespace n { static int nf() { return 1000000; } int na() { return cf<nf>(); } }   // a namespace's static function, named bare in it
int b();
int a() { return n::na() + T<&s>::get() + T<arr>::get() + rf<s>() + cf<fn>() + T<&n::ns>::get() + at(1) + T<&C::m>::get() + cf<C::f>() + T<&D::m>::get() + sf(1); }
int main() { printf("%d %d\n", a(), b()); return 0; }
