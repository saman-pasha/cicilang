// a member template's instances and templates over a template-id of a value parameter (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
struct K {
  template<class T> int a1(const T) { return 0; }
  template<class T> int a2(T, T *) { return 0; }
  template<class T> int a3(T[2]) { return 0; }
  template<class T> int a4(T (T)) { return 0; }
  template<class T> int a5(T (*)(T)) { return 0; }
  template<class T> int a6(const T, T[2]) { return 0; }
};
template<class T, int N> struct Arr { T v[N]; };
template<class T, int N> int fd(Arr<T, N> &) { return N; }
template<class T, int N> int fe(Arr<T, N> *, Arr<T, 2> &) { return N; }
template<int N> int ff(Arr<char, N> &) { return N; }
template<class T, T V> struct Val {};
template<class T, T V> int fg(Val<T, V>) { return 0; }
template<bool B> struct Bo {};
template<bool B> int fh(Bo<B>, Bo<!B>) { return 0; }
int main() { K k; int a[2]; Arr<int, 4> ar; Arr<int, 2> a2; Arr<char, 3> ac; Val<int, 5> v; Bo<true> bt; Bo<false> bf; return k.a1(1) + k.a2(1, a) + k.a3(a) + k.a4<int>(nullptr) + k.a5<int>(nullptr) + k.a6(1, a) + fd(ar) + fe(&ar, a2) + ff(ac) + fg(v) + fh(bt, bf); }
