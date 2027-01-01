extern "C" int printf(const char *, ...);
template <class T> T &&dv(); template <int N> struct Tag { static const int v = N; }; template <class T> struct V {}; template <class T, class U = int> struct P {}; template <class T, class U> struct Q {}; template <int N> struct I {}; template <class T, int N> struct Ar {}; template <class... Ts> struct Tu {}; template <class T, int N = 3> struct Dn {}; template <template <class> class TT> struct Hh {}; //u
template <class T, template <class> class TT> Tag<1> f(TT<T>); Tag<9> f(...); template <class T, class U, template <class, class> class TT> Tag<1> g(TT<T, U>); Tag<9> g(...); template <template <class...> class TT, class... Ts> Tag<1> h(TT<Ts...>); Tag<9> h(...); template <template <int> class TT, int N> Tag<1> k(TT<N>); Tag<9> k(...); template <class T, int N, template <class, int> class TT> Tag<1> m(TT<T, N>); Tag<9> m(...); //u
template <template <auto> class TT, auto N> Tag<1> n(TT<N>); Tag<9> n(...); template <template <class> class TT> Tag<1> o(Hh<TT>); Tag<9> o(...); template <class A> struct X { static const int v = 0; }; template <template <class> class TT, class T> struct X<TT<T>> { static const int v = 1; }; template <template <int> class TT, int N> struct X<TT<N>> { static const int v = 2; }; template <template <class, class> class TT, class T, class U> struct X<TT<T, U>> { static const int v = 3; }; //u
int main() { int x = 0; const int c = 1; int r[3]; const char s[4] = "abc";
  printf("0:%d ", decltype(f(dv<V<int>>()))::v); //c
  printf("1:%d ", decltype(g(dv<V<int>>()))::v); //c
  printf("2:%d ", decltype(h(dv<V<int>>()))::v); //c
  printf("3:%d ", decltype(k(dv<V<int>>()))::v); //c
  printf("4:%d ", decltype(m(dv<V<int>>()))::v); //c
  printf("5:%d ", decltype(n(dv<V<int>>()))::v); //c
  printf("6:%d ", decltype(o(dv<V<int>>()))::v); //c
  printf("7:%d\n", decltype(f(dv<P<int>>()))::v); //c
  printf("8:%d ", decltype(g(dv<P<int>>()))::v); //c
  printf("9:%d ", decltype(h(dv<P<int>>()))::v); //c
  printf("10:%d ", decltype(k(dv<P<int>>()))::v); //c
  printf("11:%d ", decltype(m(dv<P<int>>()))::v); //c
  printf("12:%d ", decltype(n(dv<P<int>>()))::v); //c
  printf("13:%d ", decltype(o(dv<P<int>>()))::v); //c
  printf("14:%d ", decltype(f(dv<P<int, char>>()))::v); //c
  printf("15:%d\n", decltype(g(dv<P<int, char>>()))::v); //c
  printf("16:%d ", decltype(h(dv<P<int, char>>()))::v); //c
  printf("17:%d ", decltype(k(dv<P<int, char>>()))::v); //c
  printf("18:%d ", decltype(m(dv<P<int, char>>()))::v); //c
  printf("19:%d ", decltype(n(dv<P<int, char>>()))::v); //c
  printf("20:%d ", decltype(o(dv<P<int, char>>()))::v); //c
  printf("21:%d ", decltype(f(dv<Q<int, int>>()))::v); //c
  printf("22:%d ", decltype(g(dv<Q<int, int>>()))::v); //c
  printf("23:%d\n", decltype(h(dv<Q<int, int>>()))::v); //c
  printf("24:%d ", decltype(k(dv<Q<int, int>>()))::v); //c
  printf("25:%d ", decltype(m(dv<Q<int, int>>()))::v); //c
  printf("26:%d ", decltype(n(dv<Q<int, int>>()))::v); //c
  printf("27:%d ", decltype(o(dv<Q<int, int>>()))::v); //c
  printf("28:%d ", decltype(f(dv<I<2>>()))::v); //c
  printf("29:%d ", decltype(g(dv<I<2>>()))::v); //c
  printf("30:%d ", decltype(h(dv<I<2>>()))::v); //c
  printf("31:%d\n", decltype(k(dv<I<2>>()))::v); //c
  printf("32:%d ", decltype(m(dv<I<2>>()))::v); //c
  printf("33:%d ", decltype(n(dv<I<2>>()))::v); //c
  printf("34:%d ", decltype(o(dv<I<2>>()))::v); //c
  printf("35:%d ", decltype(f(dv<Ar<int, 2>>()))::v); //c
  printf("36:%d ", decltype(g(dv<Ar<int, 2>>()))::v); //c
  printf("37:%d ", decltype(h(dv<Ar<int, 2>>()))::v); //c
  printf("38:%d ", decltype(k(dv<Ar<int, 2>>()))::v); //c
  printf("39:%d\n", decltype(m(dv<Ar<int, 2>>()))::v); //c
  printf("40:%d ", decltype(n(dv<Ar<int, 2>>()))::v); //c
  printf("41:%d ", decltype(o(dv<Ar<int, 2>>()))::v); //c
  printf("42:%d ", decltype(f(dv<Tu<>>()))::v); //c
  printf("43:%d ", decltype(g(dv<Tu<>>()))::v); //c
  printf("44:%d ", decltype(h(dv<Tu<>>()))::v); //c
  printf("45:%d ", decltype(k(dv<Tu<>>()))::v); //c
  printf("46:%d ", decltype(m(dv<Tu<>>()))::v); //c
  printf("47:%d\n", decltype(n(dv<Tu<>>()))::v); //c
  printf("48:%d ", decltype(o(dv<Tu<>>()))::v); //c
  printf("49:%d ", decltype(f(dv<Tu<int>>()))::v); //c
  printf("50:%d ", decltype(g(dv<Tu<int>>()))::v); //c
  printf("51:%d ", decltype(h(dv<Tu<int>>()))::v); //c
  printf("52:%d ", decltype(k(dv<Tu<int>>()))::v); //c
  printf("53:%d ", decltype(m(dv<Tu<int>>()))::v); //c
  printf("54:%d ", decltype(n(dv<Tu<int>>()))::v); //c
  printf("55:%d\n", decltype(o(dv<Tu<int>>()))::v); //c
  printf("56:%d ", decltype(f(dv<Tu<int, char>>()))::v); //c
  printf("57:%d ", decltype(g(dv<Tu<int, char>>()))::v); //c
  printf("58:%d ", decltype(h(dv<Tu<int, char>>()))::v); //c
  printf("59:%d ", decltype(k(dv<Tu<int, char>>()))::v); //c
  printf("60:%d ", decltype(m(dv<Tu<int, char>>()))::v); //c
  printf("61:%d ", decltype(n(dv<Tu<int, char>>()))::v); //c
  printf("62:%d ", decltype(o(dv<Tu<int, char>>()))::v); //c
  printf("63:%d\n", decltype(f(dv<Dn<int>>()))::v); //c
  printf("64:%d ", decltype(g(dv<Dn<int>>()))::v); //c
  printf("65:%d ", decltype(h(dv<Dn<int>>()))::v); //c
  printf("66:%d ", decltype(k(dv<Dn<int>>()))::v); //c
  printf("67:%d ", decltype(m(dv<Dn<int>>()))::v); //c
  printf("68:%d ", decltype(n(dv<Dn<int>>()))::v); //c
  printf("69:%d ", decltype(o(dv<Dn<int>>()))::v); //c
  printf("70:%d ", decltype(f(dv<Dn<int, 4>>()))::v); //c
  printf("71:%d\n", decltype(g(dv<Dn<int, 4>>()))::v); //c
  printf("72:%d ", decltype(h(dv<Dn<int, 4>>()))::v); //c
  printf("73:%d ", decltype(k(dv<Dn<int, 4>>()))::v); //c
  printf("74:%d ", decltype(m(dv<Dn<int, 4>>()))::v); //c
  printf("75:%d ", decltype(n(dv<Dn<int, 4>>()))::v); //c
  printf("76:%d ", decltype(o(dv<Dn<int, 4>>()))::v); //c
  printf("77:%d ", decltype(f(dv<Hh<V>>()))::v); //c
  printf("78:%d ", decltype(g(dv<Hh<V>>()))::v); //c
  printf("79:%d\n", decltype(h(dv<Hh<V>>()))::v); //c
  printf("80:%d ", decltype(k(dv<Hh<V>>()))::v); //c
  printf("81:%d ", decltype(m(dv<Hh<V>>()))::v); //c
  printf("82:%d ", decltype(n(dv<Hh<V>>()))::v); //c
  printf("83:%d ", decltype(o(dv<Hh<V>>()))::v); //c
  printf("84:%d ", X<V<int>>::v); //c
  printf("85:%d ", X<I<3>>::v); //c
  printf("86:%d ", X<Q<int, char>>::v); //c
  printf("87:%d ", X<Ar<int, 1>>::v); //c
  printf("88:%d ", X<int>::v); //c
  printf("89:%d ", X<P<int>>::v); //c
  printf("90:%d ", X<P<int, char>>::v); //c
  printf("91:%d ", X<Dn<int>>::v); //c
  printf("92:%d ", X<Dn<int, 4>>::v); //c
  printf("93:%d ", X<Tu<int>>::v); //c
  printf("94:%d ", X<Tu<int, char>>::v); //c
  printf("95:%d ", X<Tu<>>::v); //c
  printf("96:%d ", X<Hh<V>>::v); //c
  return 0; }
