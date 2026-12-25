struct Mt { int a; int m() { return a; } }; struct Pl { int a; };
template <class T> T t(int k) { return T(k); } template <class T> T t2(int k) { return static_cast<T>(k); } template <class T> T t3(int k) { return T(k, k); } template <class T> int t4(int k) { return T(k).a; }
void f() { t<Mt>(4); t<Pl>(4); t2<Pl>(1); t3<Pl>(1); t4<Pl>(1); t4<Mt>(1); }
Mt w = t<Mt>(4);
template <class T> auto s(int k) -> decltype(T(k)) { return k; } template <class T> int s(...) { return 1; } int z = s<Pl>(1);
