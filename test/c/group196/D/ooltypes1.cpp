// a definition out of its class that differs from its declaration by a type, and one out of a class template that declares it not (1.6.196)
template <class T, int N> struct D { static int q; void f(); int g(int); template <class U> void mt(U); struct I { int z(); }; };
template <class T, int N> int D<T, N>::r = 1;
template <class T, int N> void D<T, N>::h() { }
template <class T, int N> void D<T, N>::f() const { }
template <class T, int N> int D<T, N>::g(int, int) { return 1; }
template <class T, int N> int D<T, N>::q = 1;
template <class U, int M> void D<U, M>::f() { }
template <class T, int N> template <class U> void D<T, N>::mt(U) { }
template <class T, int N> int D<T, N>::I::z() { return 1; }
template <class T, int N> int D<T, N>::I::zz() { return 1; }
template <class T, int N> long D<T, N>::g(int) { return 1; }
struct S { static int s; int m(int); int k(int, long); void o(int); void o(char *); int p(const char *); int cp(const int); static double sd; int kk(int); int kk(int, int); };
long S::s = 1;
long S::m(int a) { return a; }
int S::k(int a, int b) { return a + b; }
void S::o(double d) { }
int S::p(char *q) { return 0; }
int S::cp(int q) { return q; }
const double S::sd = 1;
int S::kk(long a) { return 0; }
int S::kk(int a, long b) { return 0; }
int main() { return 0; }
