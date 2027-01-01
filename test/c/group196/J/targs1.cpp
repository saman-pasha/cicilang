// template arguments that their template does not take
template<class T> T tf(T t) { return t; }
template<class T> struct tc { T x; };
template<class T, class U = int> struct td { T x; U y; };
template<class T, int N> struct te { T x[N]; };
template<int N> int ti() { return N; }
template<class T, class... R> int tp(T t, R... r) { return sizeof...(R); }
struct S { template<class T> int m(T t) { return 0; } };
int f(int p, S s) {
  tf<int, int>(1);
  tc<int, int> a;
  tc<1> b;
  tc<> c;
  td<int> e; td<int, long> e2;
  td<> g;
  td<int, int, int> h;
  te<int> i;
  te<3, 3> j;
  te<int, int> k;
  ti<int>();
  ti<1, 2>();
  ti<1>();
  tp<int, long>(1, 2);
  tf<1>(2);
  tc<p> l;
  te<int, p> m;
  ti<p>();
  return 0;
}
tc<int, int> ga; int u(tc<int, long> *q);
