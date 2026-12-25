// structured bindings by auto && and const auto & over calls ([dcl.struct.bind]/1; 1.6.214)
extern "C" int printf(const char *, ...);
struct K { int v, w; }; K gk{1, 2}; K &kr() { return gk; } K kv() { return {5, 6}; } struct KM { K k; K &get() { return k; } const K &cget() const { return k; } }; template <class T> T &id(T &t) { return t; }
struct Z { Z() { { auto &&[a, b] = kr(); a = 10; b++; } { const auto &[a, b] = kr(); gk.v = 11; printf("%d %d\n", a, b); } { auto &&[a, b] = kv(); a++; printf("%d %d\n", a, b); } KM m{{3, 4}}; { auto &&[a, b] = m.get(); a = 30; } { auto &&[a, b] = id(m.k); b = 40; } { auto &&[a, b] = static_cast<K &&>(m.k); a++; } const auto &[c, d] = m.cget(); m.k.v = 77; printf("%d %d\n", c, d); int ar[2] = {1, 2}; auto &&[e, f] = id(ar); e = 9; printf("%d\n", ar[0]);
 K q[2] = {{1, 2}, {3, 4}}; for (auto &&[x, y] : q) x += y; for (const auto &[x, y] : q) printf("%d ", x); printf("\n"); } } z;
int main() { return 0; }
