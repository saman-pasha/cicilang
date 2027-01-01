// ... (1.6.214)
template <class K> struct Hash { int operator()(K k) const { return 0; } };
template <class K, int N = 16, class H = Hash<K>> class Map { struct Node { K k; int next; }; Node ns[N]; [[no_unique_address]] H h; public: int f() { return h(1); } };
int main() { Map<int> m; return m.f(); }
