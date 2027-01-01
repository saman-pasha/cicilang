// clang++'s symbols of an instance's hidden friends, of a member class template's members and of a pack, called through asm labels
extern "C" int printf(const char *, ...);
#include <tuple>
template <class T> struct B { int n; friend int fr(B b) { return b.n + (int)sizeof(T); } friend bool operator==(const B &a, const B &b) { return a.n == b.n; } };
struct O { template <class T> struct In { int n; int h() const { return n; } friend int g(const In &i) { return i.n * 2; } }; template <class T> struct Jn { int n; int h() const { return n * 100; } }; };
template <class... U> struct R { int n; int f() { return n + (int)sizeof...(U); } }; namespace n { template <long M, class... U> struct S { int n; int f(R<U...> r) { return n + (int)M + r.n; } }; }
int tu(std::tuple<int, char> t) { return std::get<0>(t); }
int s1(B<int>) asm("_Z2fr1BIiE"); int s2(B<char>) asm("_Z2fr1BIcE"); bool s3(const B<int> &, const B<int> &) asm("_ZeqRK1BIiES2_"); int s4(const O::In<int> &) asm("_Z1gRKN1O2InIiEE");
int s5(const O::In<int> *) asm("_ZNK1O2InIiE1hEv"); int s6(const O::Jn<int> *) asm("_ZNK1O2JnIiE1hEv"); int s7(R<int, char> *) asm("_ZN1RIJicEE1fEv"); int s8(n::S<3, int> *, R<int>) asm("_ZN1n1SILl3EJiEE1fE1RIJiEE"); int s9(std::tuple<int, char>) asm("_Z2tuNSt3__15tupleIJicEEE");
int main() {
  B<int> a{1}; B<char> b{2}; O::In<int> i{3}; O::Jn<int> j{4}; R<int, char> r{5}; n::S<3, int> s{6}; R<int> q{7};
  printf("%d %d %d %d %d %d %d %d %d\n", fr(a), fr(b), a == a, g(i), i.h(), j.h(), r.f(), s.f(q), tu({8, 'a'}));
  printf("%d %d %d %d %d %d %d %d %d\n", s1(a), s2(b), s3(a, a), s4(i), s5(&i), s6(&j), s7(&r), s8(&s, q), s9({8, 'a'}));
}
