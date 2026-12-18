// the same in a namespace, over an expression of a value parameter, a class template's member templates and a decltype result (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
namespace n { template<class T, int N> struct Arr { T v[N]; }; template<bool B> struct Bo {};
  template<class T, int N> int fe(Arr<T, N> *, Arr<T, 2> &, Arr<T, N> *) { return N; }
  template<bool B> int fh(Bo<B>, Bo<!B>, Bo<B>) { return 0; }
  template<class T, int N> int fs(Arr<T, N + 1> &, Arr<T, sizeof(T)> &, Arr<T, N - 1> *) { return N; }
  struct K { template<class T, int N> int km(Arr<T, N> &, T (&)[N]) const { return N; } template<class T> static int ks(T, Arr<T, 2> &) { return 0; } };
}
template<class T> struct W { template<class U> int wm(T, U, U *) { return 0; } template<class U, int N> static int ws(U (&)[N], T) { return N; } };
template<class T> auto fr(T a) -> decltype(a + 1) { return a + 1; }
template<class T, class U> auto fr2(T a, U b) -> decltype(a * b) { return a * b; }
int main() { n::Arr<int, 4> ar; n::Arr<int, 2> a2; n::Arr<int, 5> a5; n::Arr<int, 4> a4; n::Bo<true> bt; n::Bo<false> bf; n::K k; int a[4]; W<long> w; int i = 0;
  return n::fe(&ar, a2, &ar) + n::fh(bt, bf, bt) + n::fs<int, 4>(a5, a4, nullptr) + k.km(ar, a) + n::K::ks(1, a2) + w.wm(1L, 2, &i) + W<long>::ws(a, 1L) + fr(1) + (int)fr2(1, 2.0); }
