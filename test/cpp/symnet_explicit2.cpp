// explicit instantiations whose arguments the declarator alone gives (1.6.172): each makes the instance that clang++ makes
struct S { template <class T> T m(T x) { return x + 1; } template <class T> static T s(T x) { return x * 2; } };
template int S::m(int);
template long S::s(long);
template <class T> T fr(T x) { return x - 1; }
template int fr(int);
template <class T> struct B { template <class U> U mm(U x) { return x; } };
template int B<char>::mm(int);
namespace n { template <class T> T nf(T x) { return x - 1; } struct W { template <class T, class U> T two(T a, U b) const { return a + (T)b; } };
  namespace in { template <class T> T deep(T x) { return x * 5; } } }
template int n::nf(int);
template long n::W::two(long, char) const;
template double n::in::deep(double);
struct P { template <class... Ts> int cnt(Ts...) { return sizeof...(Ts); } template <class T> int ov(T) { return 1; } template <class T> int ov(T, T) { return 2; }
  struct In { template <class T> T id(T x) { return x; } }; };
template int P::cnt(int, char, long);
template int P::ov(double, double);
template short P::In::id(short);
template <class... Ts> int fcnt(Ts...) { return sizeof...(Ts); }
template <class A, class... Ts> A first(A a, const Ts &...) { return a; }
template int fcnt(int, char);
template long first(long, const int &, const char &);
namespace ca { template <class T> T tw(T x) { return x + x; } }
namespace cb { template <class T> T tw(T x) { return x * 3; } }
template int cb::tw(int);
template long ca::tw(long);
