/* the names of the instances in clang's notes: a namespace's, an operator's, a class template's operator (1.6.196) */
namespace n1 { namespace n2 {
template <class T> int f(T t) { signed char c = 300; return c + (int)t; }
struct A { int v; };
template <class T> bool operator<(A a, T t) { signed char c = 301; return a.v < c + t; }
template <class T> struct B { T v; int st(int k) { signed char c = 302; return c + k; } bool operator==(int k) const { signed char c = 303; return k == c; } static int ss() { signed char c = 304; return c; } bool operator<(int k) const { signed char c = 312; return k < c; } int operator()(int k) { signed char c = 313; return k + c; } template <class U> int mt(U u) { signed char c = 305; return c + (int)u; } };
struct P { template <class U> int operator()(U u) { signed char c = 306; return c + (int)u; } template <class U> int operator[](U u) { signed char c = 307; return c + (int)u; } };
} }
template <class T> int operator+(n1::n2::A a, T *t) { signed char c = 308; return c + a.v + (t != 0); }
template <class T, class U> int two(T t, U u) { signed char c = 309; return c + (int)t + (int)u; }
template <int N> int val() { signed char c = 310; return c + N; }
template <class... Ts> int pk(Ts... ts) { signed char c = 311; return c + (int)sizeof...(ts); }
int main() {
  n1::n2::A a = {1};
  int x = n1::n2::f(1);
  if (a < 3) x++;
  n1::n2::B<int> b;
  b.st(2);
  if (b == 2) x++;
  b.ss();
  if (b < 2) x++;
  b(2);
  b.mt(3.5);
  n1::n2::P p;
  p(3);
  p[4];
  a + &x;
  two(1, 2.5);
  val<4>();
  pk(1, 2.5, 'c');
  pk();
  return x;
}
