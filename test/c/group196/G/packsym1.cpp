// a class template's pack is one argument of its symbol, `J ... E' (Itanium 5.1.5.4): each function is called by clang++'s name of it
extern "C" int printf(const char *, ...);
template <class... Ts> struct Tup { int k; int get() { return k + sizeof...(Ts); } static int many() { return sizeof...(Ts); } };
template <class T, class... Ts> struct Mix { int k; int get() { return k + 10 * sizeof...(Ts); } };
template <int... Is> struct Seq { int k; int sum() { int s = k; int a[] = {0, Is...}; for (int i : a) s += i; return s; } };
template <class R, class... As> struct Fn { int n(As... as) { return sizeof...(As) + sizeof(R); } };
namespace n { template <class... Ts> struct In { template <class U, class... Us> int with(U u, Us...) { return u + sizeof...(Us) + sizeof...(Ts); } }; }
template <class... Ts> int over(Tup<Ts...> t, Tup<int, Ts...> *u) { return t.k + u->k; }
template <int... Is> int vals(Seq<Is...> s) { return s.k + sizeof...(Is); }
template <template <class...> class C, class... Ts> int ttp(C<Ts...> c) { return c.get(); }
template struct Tup<int, char>; template struct Tup<>; template struct Mix<int>; template struct Mix<int, long, char>; template struct Seq<1, 2>; template struct Seq<>; template struct Fn<long, int, char *>;
template int n::In<int, long>::with<char, int>(char, int);
template int over<char>(Tup<char>, Tup<int, char> *); template int vals<3, 4>(Seq<3, 4>); template int ttp<Tup, long, int>(Tup<long, int>);
int s1(Tup<int, char> *) __asm__("_ZN3TupIJicEE3getEv"); int s2() __asm__("_ZN3TupIJEE4manyEv"); int s3(Mix<int> *) __asm__("_ZN3MixIiJEE3getEv");
int s4(Mix<int, long, char> *) __asm__("_ZN3MixIiJlcEE3getEv"); int s5(Seq<1, 2> *) __asm__("_ZN3SeqIJLi1ELi2EEE3sumEv"); int s6(Seq<> *) __asm__("_ZN3SeqIJEE3sumEv");
int s7(Fn<long, int, char *> *, int, char *) __asm__("_ZN2FnIlJiPcEE1nEiS0_"); int s8(n::In<int, long> *, char, int) __asm__("_ZN1n2InIJilEE4withIcJiEEEiT_DpT0_");
int s9(Tup<char>, Tup<int, char> *) __asm__("_Z4overIJcEEi3TupIJDpT_EEPS0_IJiS2_EE"); int s10(Seq<3, 4>) __asm__("_Z4valsIJLi3ELi4EEEi3SeqIJXspT_EEE"); int s11(Tup<long, int>) __asm__("_Z3ttpI3TupJliEEiT_IJDpT0_EE");
int main() {
  Tup<int, char> t{5}; Mix<int> m{1}; Mix<int, long, char> m3{2}; Seq<1, 2> q{4}; Seq<> e{6}; Fn<long, int, char *> f; n::In<int, long> in;
  printf("%d %d %d %d %d %d\n", s1(&t), s2(), s3(&m), s4(&m3), s5(&q), s6(&e));
  printf("%d %d %d %d %d\n", s7(&f, 1, 0), s8(&in, 7, 2), s9(Tup<char>{3}, &t), s10(Seq<3, 4>{8}), s11(Tup<long, int>{9}));
  return 0;
}
