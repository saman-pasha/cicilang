// a false static assertion of a class template's instances: who asked each
template <class T> struct B { static_assert(sizeof(T) == 1, "B needs a char"); T t; };
template <class T, int N> struct M {
  int k;
  B<T> m;
};
template <class T> struct H { static_assert(T::ok); };
struct No { static constexpr bool ok = false; };
int main() {
  M<int, 3> x;
  H<No> h;
  B<char> c;
  return 0;
}
B<long> *p;
