template <typename T> concept Small = sizeof(T) <= 4;
template <Small T> struct Box { T t; };
template <Small T> int f(T t) { return (int)t; }
template <typename T> requires (sizeof(T) == 1 || Small<T>) int g(T) { return 1; }
int h(Small auto x) { return x; }
Small auto k() { return 1.5; }
int main() {
  Small auto x = 2.5;
  Box<double> b;
  f(1.5);
  g(2.5);
  h(3.5);
  return 0;
}
