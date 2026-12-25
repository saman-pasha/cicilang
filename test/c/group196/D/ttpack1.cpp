// a pack of template template parameters
extern "C" int printf(const char *, ...);
template <class T> struct A { T t; int a() { return 1; } }; template <class T> struct B { T b; int b1() { return 2; } }; template <class T> struct C {};
template <template <class> class... Y> struct Z { static const int n = sizeof...(Y); template <class T> struct All : Y<T>... { static const int m = (sizeof(Y<T>) + ... + 0); }; };
template <class T, template <class> class... Y> struct W : Y<T>... { static const int n = sizeof...(Y); int s() { return (sizeof(Y<T>) + ...); } };
template <template <class, class> class... P> struct Two {}; template <class A, class B> struct Pr { A a; B b; };
template <template <class...> class... Q> struct Any { static const int n = sizeof...(Q); Two<Pr> *p = nullptr; };
template <class T, template <class> class... Y> int f(W<T, Y...> &w) { return w.n * 10 + sizeof...(Y); }
template <template <class> class... Y> int g() { return sizeof...(Y); }
template <template <class> class First, template <class> class... Rest> struct Head { template <class T> using type = First<T>; static const int rest = sizeof...(Rest); };
template <template <class> class...> struct Anon { static const int k = 7; };
template <template <typename> typename... Y> struct Pass { using type = Z<Y...>; };
template <class T, template <class> class... Skills> class Crtp : public Skills<T>... { public: Crtp() {} int both() { return this->a() + this->b1(); } };
int main() { W<int, A, B> w; w.t = 3; w.b = 4; Z<A, B>::All<char> al; al.t = 'x'; Head<B, A, C>::type<double> h; h.b = 2.5; Crtp<long, A, B> c;
  printf("%d %d %d %d\n", Z<A, B>::n, Z<>::n, w.t + w.b, w.s()); printf("%d %d %d %d %d\n", f(w), g<A, B, C>(), g<>(), Anon<A>::k, Pass<A, C, B>::type::n);
  printf("%d %c %.1f %d %d %d\n", (int) sizeof al, al.t, h.b, Head<B, A, C>::rest, Any<A, Pr, Z<A>::All>::n, c.both()); printf("%d\n", (int) Z<A, B>::All<short>::m); return 0; }
