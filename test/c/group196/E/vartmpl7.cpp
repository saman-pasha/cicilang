extern "C" int printf(const char *, ...);
template <class T> constexpr T pi = T(3.25); template <class T> const int sz = sizeof(T); struct P { template <int N> static constexpr int tw = N * 2; }; int rd(const int &r) { return r; } const int *pk(const int *p) { return p; }
template <class T> struct Lim { static constexpr T mx = T(~0); }; template <class T> constexpr T big = Lim<T>::mx;
int main() { const double *p = &pi<double>; printf("%g %d\n", *p, &pi<double> == p); printf("%d %d %d\n", rd(sz<long>), *pk(&sz<char>), *pk(&P::tw<4>)); printf("%u\n", big<unsigned>); }
