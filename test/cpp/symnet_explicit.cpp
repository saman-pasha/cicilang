// explicit instantiations of member templates and of function templates, definitions and declarations, a const, a volatile and a static member's, a namespace's class's and a class template's member template (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
struct M { template <class T> int mt(const T, T[2]) const; template <class T, int N> static int ma(T (&)[N], const T); template <class T> T mv(T) volatile; };
template <class T> int M::mt(const T a, T b[2]) const { return (int)a + (int)b[1]; }
template <class T, int N> int M::ma(T (&a)[N], const T b) { return N + (int)a[0] + (int)b; }
template <class T> T M::mv(T a) volatile { return a; }
template int M::mt<int>(const int, int[2]) const;
template int M::mt<char>(const char, char[2]) const;
template int M::ma<long, 3>(long (&)[3], const long);
template double M::mv<double>(double) volatile;
struct H { template <class T> int ht(T) const; template <class T> static T hs(T *, const T &); };
extern template int H::ht<int>(int) const;
extern template long H::hs<long>(long *, const long &);
namespace n { struct Q { template <class T, class U> U qt(T, U *) const; }; template <class T, class U> U Q::qt(T, U *p) const { return *p; } template int Q::qt<char, int>(char, int *) const; }
template <class T> struct W { template <class U> int wm(T, U) const; };
template <class T> template <class U> int W<T>::wm(T, U) const { return 1; }
template <class T> T twice(T x) { return x + x; }
template int twice<int>(int);
extern template long twice<long>(long);
int use(const H &h, long *p) { W<long> w; return h.ht(1) + (int)H::hs(p, *p) + w.wm(1L, 'c') + (int)twice(2L); }
int main() { return 0; }
