struct N { N(int) {} };
struct M { N n; void bad(); };
template <class T> T &&dv() noexcept;
template <class T> struct H { template <class U> void mk(U *p) { U x; (void)x; } template <class U> int sz(U u) { return u.none; } void pl() { T x; (void)x; } static int st(int) { T x; return 0; } };
template <class U> void fr(U *) { U x; (void)x; }
template <class U> int fi(U u) { return u.none; }
template <class T, class = void> struct D1 { static const bool v = false; };
template <class T> struct D1<T, decltype((void)dv<H<int>>().mk(dv<T *>()))> { static const bool v = true; };
template <class T, class = void> struct D2 { static const bool v = false; };
template <class T> struct D2<T, decltype((void)fr(dv<T *>()))> { static const bool v = true; };
template <class T, class = void> struct D3 { static const bool v = false; };
template <class T> struct D3<T, decltype((void)fi(dv<T>()))> { static const bool v = true; };
template <class T, class = void> struct D4 { static const bool v = false; };
template <class T> struct D4<T, decltype((void)dv<H<int>>().sz(dv<T>()))> { static const bool v = true; };
template <class T, class = void> struct D5 { static const bool v = false; };
template <class T> struct D5<T, decltype((void)dv<H<T>>().pl())> { static const bool v = true; };
template <class T, class = void> struct D6 { static const bool v = false; };
template <class T> struct D6<T, decltype((void)H<T>::st(1))> { static const bool v = true; };
static_assert(D1<N>::v, "1");
static_assert(D2<N>::v, "2");
static_assert(D3<N>::v, "3");
static_assert(D4<N>::v, "4");
static_assert(D5<N>::v, "5");
static_assert(D6<N>::v, "6");
static_assert(sizeof(fi(N(1))) == sizeof(int), "7");
static_assert(sizeof(dv<H<int>>().sz(N(1))) == sizeof(int), "8");
static_assert(!noexcept(fr((N *)0)), "9");
decltype(fi(N(1))) a = 3;
int main() { decltype(dv<H<int>>().sz(N(1))) b = 4; return a + b - 7 + (int)sizeof(fi(N(1))) - (int)sizeof(int); }
