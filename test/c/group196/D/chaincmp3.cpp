struct A { int v; A operator<(const A &o) const { return A{v < o.v ? v : o.v}; } operator bool() const { return v != 0; } };
template <class T> struct Box { static const int n = 1; };
template <class T, int N> int pick(T t) { return t + N; }
int main() {
  A a{1}, b{2}, c{3};
  int i = 1, j = 2;
  bool r = (a < b < c) ? true : false;
  bool q = (i < j) == true;
  int m = pick<int, Box<int>::n>(3);
  if (i < Box<int>::n) return 9;
  return r && q ? m : 1;
}
