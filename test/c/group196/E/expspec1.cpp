extern "C" int printf(const char *, ...);
template <class T> struct Name {
  static const char *get() { return "?"; }
  int id() { return 0; }
  int id(int k) { return k; }
  int cid() const { return 1; }
  int cid() { return 2; }
  T twice(T x) { return x + x; }
  int n; static int count; static int other;
  Name() : n(1) {}
  Name(int k) : n(k) {}
  ~Name() { printf("~generic "); }
  int operator()(int a) { return a; }
  operator int() { return 3; }
  template <class U> int conv(U u) { return 4; }
  struct In { int v() { return 5; } };
};
template <class T> int Name<T>::count = 10;
template <class T> int Name<T>::other = 20;
template <> const char *Name<int>::get() { return "int"; }
template <> const char *Name<int *>::get() { return "int *"; }
template <> int Name<long>::id() { return 7; }
template <> int Name<long>::id(int k) { return k * 10; }
template <> int Name<int>::cid() const { return 11; }
template <> long Name<long>::twice(long x) { return x * 200; }
template <> int Name<int>::count = 99;
template <> Name<char>::Name() : n(42) {}
template <> Name<char>::Name(int k) : n(k + 1000) {}
template <> Name<char>::~Name() { printf("~char "); }
template <> int Name<short>::operator()(int a) { return a + 500; }
template <> Name<short>::operator int() { return 33; }
template <> template <> int Name<int>::conv(double u) { return 44; }
template <> template <class U> int Name<long>::conv(U u) { return 45; }
template <> int Name<long>::In::v() { return 55; }
int main() {
  printf("%s %s %s\n", Name<int>::get(), Name<int *>::get(), Name<char>::get());
  { Name<long> l; Name<int> i; const Name<int> ci; Name<char> c, c2(5); Name<short> s;
    printf("%d %d %d %d\n", l.id(), l.id(3), i.id(), i.id(3));
    printf("%d %d %d\n", i.cid(), ci.cid(), l.cid());
    printf("%ld %d\n", l.twice(2), i.twice(2));
    printf("%d %d %d\n", Name<int>::count, Name<long>::count, Name<int>::other);
    printf("%d %d %d\n", c.n, c2.n, i.n);
    printf("%d %d %d %d\n", s(1), i(1), (int)s, (int)i);
    printf("%d %d %d\n", i.conv(1.5), i.conv(1), l.conv(1));
    Name<long>::In a; Name<int>::In b; printf("%d %d\n", a.v(), b.v()); }
  printf("\n");
}
