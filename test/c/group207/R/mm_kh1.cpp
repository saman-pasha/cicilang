#include <iostream>
struct P { int x, y; friend std::ostream &operator<<(std::ostream &os, const P &p) { return os << "(" << p.x; } };
struct Q { int v; template <class S> friend S &operator<<(S &os, const Q &q) { return os << "Q" << q.v; } };
int main() { std::cout << P{1, 2} << " " << Q{7} << std::endl; }
