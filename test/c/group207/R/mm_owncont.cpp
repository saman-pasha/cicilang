#ifdef CCL
#define TIE(x) tie x
#else
#define TIE(x)
#define own
#define move(x) (x)
#endif
extern "C" int printf(const char *, ...); extern "C" void *malloc(unsigned long); extern "C" void free(void *); extern "C" void *memcpy(void *, const void *, unsigned long); extern "C" unsigned long strlen(const char *);
namespace col {
template <class K, class V> struct Entry { K key; V val; }; 
template <class K, class V, int B = 8> class HashMap { struct Node { Entry<K, V> e; own Node *next; Node(const K &k, const V &v) noexcept : e{ k, v }, next(nullptr) {} ~Node() { delete next; } };
  own Node *b[B]; int n = 0; static unsigned h(const K &k) noexcept { return static_cast<unsigned>(k) * 2654435761u >> 24; }
public: HashMap() noexcept { for (int i = 0; i < B; i++) b[i] = nullptr; } HashMap(const HashMap &) = delete; ~HashMap() { for (int i = 0; i < B; i++) delete b[i]; }
  V &operator[](const K &k) noexcept TIE(this) { unsigned i = h(k) % B; for (Node *p = b[i]; p; p = p->next) if (p->e.key == k) return p->e.val; own Node *q = new Node(k, V()); q->next = move(b[i]); b[i] = move(q); ++n; return b[i]->e.val; }
  const V *find(const K &k) const noexcept TIE(this) { for (const Node *p = b[h(k) % B]; p; p = p->next) if (p->e.key == k) return &p->e.val; return nullptr; } int size() const noexcept { return n; }
  template <class F> void each(F f) const noexcept { for (int i = 0; i < B; i++) for (const Node *p = b[i]; p; p = p->next) f(p->e); } };
class Text { own char *d; unsigned long n; public: Text(const char *s = "") noexcept : d(static_cast<char *>(malloc(strlen(s) + 1))), n(strlen(s)) { memcpy(d, s, n + 1); } Text(const Text &o) noexcept : Text(o.d) {} Text(Text &&o) noexcept : d(move(o.d)), n(o.n) { o.d = nullptr; o.n = 0; } ~Text() { free(d); }
  Text &operator=(const Text &o) noexcept { if (this != &o) { own char *t = static_cast<char *>(malloc(o.n + 1)); memcpy(t, o.d, o.n + 1); free(d); d = move(t); n = o.n; } return *this; }
  Text operator+(const Text &o) const noexcept { Text r; free(r.d); r.d = static_cast<char *>(malloc(n + o.n + 1)); memcpy(r.d, d, n); memcpy(r.d + n, o.d, o.n + 1); r.n = n + o.n; return r; } const char *c() const noexcept TIE(this) { return d; } unsigned long size() const noexcept { return n; } friend bool operator==(const Text &a, const Text &b) noexcept { if (a.n != b.n) return false; for (unsigned long i = 0; i < a.n; i++) if (a.d[i] != b.d[i]) return false; return true; } };
}
template <class T> class Tree { struct N { T v; own N *l, *r; explicit N(T v) noexcept : v(v), l(nullptr), r(nullptr) {} ~N() { delete l; delete r; } }; own N *root = nullptr; int cnt = 0; static int depth(const N *n) noexcept { if (!n) return 0; int a = depth(n->l), b = depth(n->r); return 1 + (a > b ? a : b); } template <class F> static void walk(const N *n, F &f) { if (n) { walk(n->l, f); f(n->v); walk(n->r, f); } }
public: Tree() = default; ~Tree() { delete root; } bool add(T v) noexcept { if (!root) { root = new N(v); ++cnt; return true; } N *p = root; for (;;) { if (v == p->v) return false; if (v < p->v) { if (!p->l) { p->l = new N(v); break; } p = p->l; } else { if (!p->r) { p->r = new N(v); break; } p = p->r; } } ++cnt; return true; } int size() const noexcept { return cnt; } int depth() const noexcept { return depth(root); } template <class F> void walk(F f) const { walk(root, f); } };
int main() {
  own col::HashMap<int, int> *mp = new col::HashMap<int, int>();
#ifdef CCL
  defer(mp) { delete mp; }
#endif
  { col::HashMap<int, int> &m = *mp; for (int i = 0; i < 40; i++) m[i % 13] += i; int s = 0; m.each([&s](const col::Entry<int, int> &e) { s += e.key * e.val; }); printf("%d %d %d %s\n", m.size(), m[3], s, m.find(99) ? "yes" : "no"); }
#ifndef CCL
  delete mp;
#endif
 
  col::Text a("hello"), b(" world"); col::Text c = a + b; a = c; a = a; printf("%s %lu %d %d\n", a.c(), c.size(), a == c, a == b);
  Tree<int> t; const int xs[] = { 50, 30, 70, 20, 40, 60, 80, 30 }; for (int x : xs) t.add(x); int k = 0; t.walk([&k](int v) { k = k * 3 + v; }); printf("%d %d %d\n", t.size(), t.depth(), k);
  return 0;
}
