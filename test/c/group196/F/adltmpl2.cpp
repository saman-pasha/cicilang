extern "C" int printf(const char *, ...);
template <class T> int t(T) { return 1; }
template <class T> int u(const T &) { return 1; }
template <class T> int v(T &) { return 1; }
template <class T> int w(T &&) { return 1; }
template <class T> int x(T, int) { return 1; }
namespace n {
struct A {};
template <class T> int t(T *) { return 2; }
template <class T> int u(T &) { return 2; }
template <class T> int v(const T &) { return 2; }
template <class T> int w(const T &) { return 2; }
template <class T> int x(T, long) { return 2; }
}
int main() {
  n::A b;
  const n::A c;
  printf("%d %d %d %d\n", t(b), t(&b), u(b), u(c));
  printf("%d %d %d %d %d\n", v(b), v(c), w(b), w(c), w(n::A()));
  printf("%d %d\n", x(b, 1), x(b, 1L));
}
