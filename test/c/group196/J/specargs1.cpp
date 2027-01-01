// the template arguments and the types of a specialization and of an explicit instantiation that name what nothing declares, and a specialization's own words, which no instance asked (1.6.214)
template <class T> struct Box { T v; int get(); };
template <> struct Box<nosuch> { int w; };
template struct Box<other>;
template <int N> struct Num { int a[N]; };
template <> struct Num<NN> { int b; };
template struct Num<MM>;
template <class T> int size_of(T t) { return (int)sizeof(t); }
template int size_of<gone>(gone);
template <> int size_of<gone>(gone a) { return 1; }
template <> int size_of<long>(gone);
template <> int size_of<int>(int a) {
  return zz;
}
template <> int size_of<char>(char a) {
  int *p = a;
  return 1;
}
template <> struct Box<int> {
  int v() {
    int *p = 3;
    return 1;
  }
  int mine(int k) { return k.x; }
};
template <class T> struct Pair { T v; };
template <> struct Pair<int> {
  static int asks() { return "a"; }
};
template <> struct Pair<char> {
  Pair() { q = 1; }
};
template <> int Box<char>::get() {
  int *p = 3;
  return zz;
}
static;
const;
int k = size_of(3);
int uses(Box<int> b) { return b.v(); }
int main() { return 0; }
