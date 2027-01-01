template <class K, int N = 16> class Map { struct Node { K k; int next; }; Node ns[N]; int n = 0; public: int size() const { return n; } };
int main() { Map<int> m; return m.size(); }
