// the front of a queue after its pop
#include <cstdio>
#include <queue>
int main() { std::queue<int> q; q.push(1); q.push(2); int &a = q.front(); q.pop(); std::printf("%d\n", a); return 0; }
