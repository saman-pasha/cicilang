template <class T> struct Box { T v; }; template <int I, class T> struct Leaf { T v; }; struct One : Leaf<3, char> {}; struct Two : Leaf<0, int>, Leaf<1, int> {}; template <class T> void f(Box<T>) {} template <int I, class T> int id(Leaf<I, T> &) { return I; } template <class T, class U> void g(Box<T>, U) {}
int main() {
  One o; Two t; Box<int> b;
  f(3);
  id<4>(o);
  id(t);
  g<long>(b, 1);
  f(o);
  f<long>(b);
  f<int>(3);
  id(b);
  id(3);
}
