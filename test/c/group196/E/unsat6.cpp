template <typename T> concept Small = sizeof(T) <= 4;
template <typename T, typename U> concept Same = __is_same(T, U);
template <Same<int>... Ts> int all(Ts... ts) { return sizeof...(ts); }
template <Small T, Small... Ts> struct Box { };
int f(Small auto... xs) { return sizeof...(xs); }
int main() {
  Box<int, char> a;
  Box<int, char, double> b;
  Box<int> c;
  int n = all(1, 2) + all() + f(1, 'c') + f();
  all(1, 'c');
  f(1.5, 1, 2.5);
  return n;
}
