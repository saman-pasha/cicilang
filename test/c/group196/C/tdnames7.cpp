// 1.6.214: the program's everyday forms of them: a list, a map, a specialization by the tag
extern "C" int printf(const char *, ...);
typedef struct Node { int v; struct Node *next; } Node; typedef struct Pt { double x, y; } Point; typedef const Point CP; typedef enum { lo, hi } Lvl; typedef struct { int a, b; } Pair2;
template <class T> struct Vec { T d[4]; int n = 0; void push(const T &t) { d[n++] = t; } T &operator[](int i) { return d[i]; } const T *begin() const { return d; } const T *end() const { return d + n; } };
template <class T> T sum(const Vec<T> &v); template <> Point sum<Point>(const Vec<Point> &v) { Point r{}; for (auto &p : v) r.x += p.x, r.y += p.y; return r; }
template <class T> struct Tr { static const char *n() { return "?"; } }; template <> struct Tr<Pt> { static const char *n() { return "pt"; } }; template <> struct Tr<Lvl> { static const char *n() { return "lvl"; } }; template <> struct Tr<Pair2> { static const char *n() { return "pair"; } }; template <class T> struct Tr<Vec<T>> { static const char *n() { return Tr<T>::n(); } };
double len(const Vec<Pt> &v) { double r = 0; for (const Point &p : v) r += p.x * p.y; return r; } int len(const Vec<Node *> &v) { return v.n; }
template <class K, class V> struct Map { struct E { K k; V v; }; Vec<E> es; V *find(const K &k) { for (int i = 0; i < es.n; ++i) if (es[i].k == k) return &es[i].v; return nullptr; } void put(K k, V v) { es.push(E{k, v}); } };
Vec<Point> mk() { Vec<struct Pt> v; v.push({1, 2}); v.push(Point{3, 4}); return v; } template <class F> auto app(F f, Point p) { return f(p); }
int main() { Vec<Pt> v = mk(); Point s = sum(v); printf("%g %g %g\n", s.x, s.y, len(v)); Node n2{2, nullptr}, n1{1, &n2}; Vec<struct Node *> ns; ns.push(&n1); ns.push(&n2); printf("%d %d\n", len(ns), ns[0]->next->v);
  Map<int, Point> m; m.put(3, {5, 6}); Map<int, Pt> &mr = m; mr.put(4, Pt{7, 8}); printf("%g %g %d\n", m.find(3)->y, mr.find(4)->x, m.find(9) == nullptr); printf("%s %s %s %s %s\n", Tr<Point>::n(), Tr<Lvl>::n(), Tr<Pair2>::n(), Tr<Vec<Point>>::n(), Tr<CP>::n()); printf("%g\n", app([](Pt p) { return p.x + p.y; }, {2, 3})); }
