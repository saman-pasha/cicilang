// a parameter after a function template's pack takes none of the written arguments (1.6.218)
template <class A, class B> struct same { static const bool v = false; };
template <class A> struct same<A, A> { static const bool v = true; };
template <class... Ts, bool F = false> constexpr int count() { return F ? -1 : (int) sizeof...(Ts); }
template <int N, class... Ts, int K = 7> constexpr int mixed(Ts... ts) { return N * 100 + (int) sizeof...(Ts) * 10 + K; }
template <int... Ns, class T> constexpr int vals(T t) { return (Ns + ... + 0) + t; }
template <class... Ts> struct R { using type = decltype(count<Ts...>()); };
int main() {
  static_assert(count<int, char>() == 2);
  static_assert(same<R<int, char, long>::type, int>::v);
  return count<int, char, double>() + mixed<1, int, char>(1, 'c') + vals<1, 2, 3>(4) - 130;
}
