[[deprecated]] int f(int);
int g() { decltype(f(1)) y = 7; decltype(auto) z = f(8); return y + z; }
[[deprecated]] int o(int); int o(long); int d(int x = o(1L));
int d2(int x = f(4));
int u() { return d2(); }
namespace a { struct [[deprecated]] In { In(int); }; } struct Der : a::In { Der() : a::In(1) {} Der(int) : In(2) {} };
template <class T> struct [[deprecated("tm")]] TT { T t; }; template <class U> struct X2 { TT<U> *p; };
template <class T> int h(T t) { return f(1) + (int)t; } int hh() { return h(1) + h(2L); }
struct [[deprecated]] Alone { int a; }; int fp1(Alone), fp2(int, Alone *); void lam() { auto l = [](Alone a) { return a.a; }; (void)l; }
