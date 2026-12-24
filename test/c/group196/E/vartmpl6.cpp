extern "C" int printf(const char *, ...);
template <int N, class T = char> int cnt = N; namespace n { template <class T> T h = 1; } struct P { template <class T> static inline T var = 5; }; template <class T> struct Q { template <class U> static inline U st = 2; }; template <class T> T gw = T(6); template <class T> static T sv = 4;
extern int i1 __asm__("_Z2gwIiE"), i2 __asm__("_Z3cntILi3EiE"), i3 __asm__("_ZN1n1hIiEE"), i4 __asm__("_ZN1P3varIiEE"), i5 __asm__("_ZN1QIcE2stIiEE");
int *svp() { long p; asm("leaq _ZL2svIiE(%%rip), %0" : "=r"(p)); return (int *)p; }
int main() { gw<int>++; cnt<3, int> += 2; n::h<int> = 9; P::var<int> *= 2; Q<char>::st<int>--; sv<int>++; printf("%d %d %d %d %d %d %d\n", i1, i2, i3, i4, i5, sv<int>, svp() == &sv<int>); }
