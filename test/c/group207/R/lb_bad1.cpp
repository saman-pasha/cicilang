#include <vector>
#include <queue>
#include <set>
int main() { int k = 1; auto cmp = [&k](int *a, int *b) { return *a * k < *b; }; std::priority_queue<int *, std::vector<int *>, decltype(cmp)> q(cmp); { int x = 3; q.push(&x); } return *q.top(); }
