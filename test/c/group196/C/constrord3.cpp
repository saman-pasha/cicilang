template <class T> concept A = __is_integral(T); template <class T> concept B = sizeof(T) >= 4; template <class T> concept C = A<T> && B<T>;
template <A T> int f(T) { return 1; }
template <B T> int f(T) { return 2; }
template <A T> int h(T) { return 1; }
template <B T> int h(T) { return 2; }
template <C T> int h(T) { return 3; }
struct S { template <A T> int m(T) { return 1; }
  template <B T> int m(T) { return 2; } };
int main() { S s; int r = h(1);
  r += f(1);
  r += f('c');
  r += s.m(1);
  return r; }
