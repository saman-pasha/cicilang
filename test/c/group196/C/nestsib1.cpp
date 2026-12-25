extern "C" int printf(const char *, ...);
struct Entry { char c; };
template <class K> struct Base { struct Item { K k; K l; }; };
template <class K, class V> struct Map : Base<V> {
  struct Entry { K key; V value; };
  union Un { Entry e; int i; };
  struct Node { Node *next; Entry e; Un u; Entry two[2]; int f() const { return sizeof(*this); } };
  struct Deep { struct Inner { Entry e; Node n; }; Inner i; };
  enum Kind { A, B }; struct K2 { Kind k; Entry e; };
};
struct D : Base<char> { struct N { Item i; ::Entry e; }; N n; };
struct Out { class In; struct User { In *p; }; class In { public: int v = 4; }; struct After { In v; }; };
struct T { typedef struct { int q; } Q; using R = Out::After; struct U { Q q; R r; }; };
int main() {
  Map<char, long> m; (void)m; Map<char, long>::Node n; printf("%d %zu %zu\n", n.f(), sizeof(Map<char, long>::Deep), sizeof(Map<char, long>::K2));
  printf("%zu %d %zu\n", sizeof(D), Out::After().v.v, sizeof(T::U));
}
