// 1.6.214: a record that holds a pointer copied through a const reference into an object's array, by a constructor and a member function
extern "C" int printf(const char *, ...);
struct Node { const char *key = nullptr; int v = 1; }; struct Pool { Node a[4]; int used = 0; int add(const Node &n) { a[used] = n; return used++; } int operator+=(const Node &n) { return add(n); } };
class Doc { Pool p; public: Doc() { Node n; n.v = 5; p.add(n); } Doc &put(const char *k, int v) { Node n; n.key = k; n.v = v; p += n; return *this; } void print() const { for (int i = 0; i < p.used; ++i) printf("%s=%d ", p.a[i].key ? p.a[i].key : "-", p.a[i].v); printf("\n"); } };
int main() { Doc d; d.put("x", 2).put("y", 3); d.print(); }
