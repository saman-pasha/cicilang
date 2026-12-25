// ... one that hands the object to another member function (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Node { int v; own Node *next; Node(int x) : v(x), next(nullptr) { fill(); } void fill() { delete next; next = new Node(*this, 1); } Node(Node &, int k) : v(k), next(nullptr) {} ~Node() { delete next; } };
int main() { own Node *a = new Node(5); defer(a) { delete a; } a->next = new Node(2); std::printf("%d\n", a->next->v); return 0; }
