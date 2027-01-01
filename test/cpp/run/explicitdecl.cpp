// explicit instantiations whose arguments the declarator alone gives: a member template's, a static one's, a class template's
// instance's member template's, a namespace's function template's by its qualified name, a parameter pack's, and the overload
// that the declarator names ([temp.explicit]/8, [temp.deduct.decl]/1; 1.6.172)
#include <cstdio>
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
int main() {
  S s; B<char> b; n::W w; P p; P::In i;
  std::printf("%d %ld %d %d\n", s.m(1), S::s(4L), fr(8), b.mm(6));
  std::printf("%d %ld %d %d %d %d\n", n::nf(8), w.two(4L, 'a'), (int)n::in::deep(2.0), p.cnt(1, 'c', 2L), p.ov(1.0, 2.0), (int)i.id((short)3));
  std::printf("%d %ld\n", fcnt(1, 'c'), first(5L, 1, 'x'));
  std::printf("%d %ld\n", cb::tw(4), ca::tw(5L));
  return 0;
}
