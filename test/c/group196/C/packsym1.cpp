// the Itanium names of functions over a template-id of a pack: each is defined by its template and called by clang++'s symbol
template <class... T> struct Tup { }; template <unsigned... I> struct Us { }; template <class A, class... T> struct Tp { }; template <class T> struct Vec { }; template <class T> struct One { }; template <template <class> class... Ms> struct L { };
namespace n { template <class T, class... R> struct Q { struct in { }; }; }
template <class... T> int f(Tup<T...>) { return 1; } template <unsigned... I> int g(Us<0, I...>) { return 2; } template <class... T> int h(Tp<char, T...>) { return 3; } template <class... T> int k(Tp<T...>) { return 4; } template <class T, class U> int m(Tup<T, U>) { return 5; }
template <class T, class... R> int o(typename n::Q<T, R...>::in) { return 6; } template <class... T> int p(Tup<Tup<T>...>) { return 7; } template <template <class> class... Ms> int kl(L<Ms...>) { return 8; } template <class T, template <class> class... Ms> int mx(T, Ms<T>...) { return 9; } template <template <class...> class... Ms> int va() { return sizeof...(Ms); }
template <class T> int q(n::Q<T, char> &, Tup<T, int> *) { return 10; } template <class... T> int r(Tp<T..., int>) { return 11; }
template int f(Tup<int, char>); template int g(Us<0, 1>); template int h(Tp<char, int>); template int k(Tp<char, int>); template int m(Tup<int, char>); template int o<int, char>(n::Q<int, char>::in); template int p(Tup<Tup<int>, Tup<char>>); template int kl(L<Vec, One>); template int kl(L<>); template int mx(int, One<int>); template int mx(int); template int va<Tup, Vec>(); template int va<Vec>(); template int va<>(); template int q(n::Q<int, char> &, Tup<int, int> *); template int r<char>(Tp<char, int>);
#ifdef __APPLE__
#define U "_"
#else
#define U ""
#endif
int f1(Tup<int, char>) __asm__(U "_Z1fIJicEEi3TupIJDpT_EE"); int g1(Us<0, 1>) __asm__(U "_Z1gIJLj1EEEi2UsIJLj0EXspT_EEE"); int h1(Tp<char, int>) __asm__(U "_Z1hIJiEEi2TpIcJDpT_EE"); int k1(Tp<char, int>) __asm__(U "_Z1kIJciEEi2TpIDpT_E"); int m1(Tup<int, char>) __asm__(U "_Z1mIicEi3TupIJT_T0_EE");
int o1(n::Q<int, char>::in) __asm__(U "_Z1oIiJcEEiN1n1QIT_JDpT0_EE2inE"); int p1(Tup<Tup<int>, Tup<char>>) __asm__(U "_Z1pIJicEEi3TupIJDpS0_IJT_EEEE"); int l1(L<Vec, One>) __asm__(U "_Z2klIJ3Vec3OneEEi1LIJDpT_EE"); int l2(L<>) __asm__(U "_Z2klITpTtTyEJEEi1LIJDpT_EE"); int x1(int, One<int>) __asm__(U "_Z2mxIiJ3OneEEiT_DpT0_IS1_E"); int x2(int) __asm__(U "_Z2mxIiTpTtTyEJEEiT_DpT0_IS0_E");
int v1() __asm__(U "_Z2vaIJ3Tup3VecEEiv"); int v2() __asm__(U "_Z2vaITpTtTpTyEJ3VecEEiv"); int v3() __asm__(U "_Z2vaITpTtTpTyEJEEiv"); int q1(n::Q<int, char> &, Tup<int, int> *) __asm__(U "_Z1qIiEiRN1n1QIT_JcEEEP3TupIJS2_iEE"); int r1(Tp<char, int>) __asm__(U "_Z1rIJcEEi2TpIDpT_iE");
extern "C" int printf(const char *, ...);
int main() { n::Q<int, char> a; printf("%d %d %d %d %d %d %d\n", f1({}), g1({}), h1({}), k1({}), m1({}), o1({}), p1({})); printf("%d %d %d %d %d %d %d %d %d\n", l1({}), l2({}), x1(1, {}), x2(1), v1(), v2(), v3(), q1(a, nullptr), r1({})); }
