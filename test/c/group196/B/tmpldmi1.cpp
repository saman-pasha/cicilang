/* a class template's default member initializers, at its definition, an implicit constructor's and the program's (1.6.196) */
namespace ns {
template <class T> struct A {
  T t;
  signed char c = 300;
  int d = 1.5;
};
}
ns::A<int> g;
struct H { ns::A<char> m; };
int f() {
  signed char q = 305;
  ns::A<short> a;
  int r = 2.5;
  signed char s = 306;
  return a.c + q + r + s;
}
int f2() {
  H h;
  return h.m.c + g.c;
}
template <class T> struct A3 {
  A3() {}
  A3(int k) : t(k) {}
  T t;
  signed char c = 300;
  int d = 1.5;
};
template <class T> struct N3 {
  T t;
  signed char c = 301;
};
struct Q { signed char q = 302; };
int main() {
  A3<int> a(3);
  A3<int> b;
  Q q;
  return a.c + b.c + q.q;
}
