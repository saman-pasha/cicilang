// an aggregate's default member initializer over a member of a library class, whose value it makes and whose function it calls (1.6.196)
#include <vector>
struct T2 { std::vector<int> v = std::vector<int>(5, 9); int n = v.size(); };
struct T3 { std::vector<int> v; int n = v.size(); }; int main() { std::vector<int> w(4, 9); T2 t{}; T2 u = {}; T3 t3{w}; T3 t4 = {w}; return t.n * 1000 + u.n * 100 + t3.n * 10 + t4.n + (int)t.v.size() - 5549; }
