// AN INSTANCE'S MEMBERS: an array, its bound a parameter, of a class that the template defines, and one with no address of its own, which is no bit-field.
extern "C" int printf(const char *, ...);
struct F { int operator()(int k) const { return k + 1; } };
template <class K> struct Hash { int operator()(int k) const { return k * 2; } };
template <class K, class V, int N = 16, class H = Hash<K>, class G = F> class Map { struct Node { K k; V v; int next; }; Node ns[N]; [[no_unique_address]] H h; [[no_unique_address]] G g; int n = 0; public: V &at(const K &k) { ns[n] = Node{ k, V(), 1 }; return ns[n++].v; } int s() { return (int) sizeof(ns) + h(n) + g(n); } };
int main() { Map<int, int> m; m.at(3) = 4; printf("%d %d\n", m.at(2), m.s()); return 0; }
