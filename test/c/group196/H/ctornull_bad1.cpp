// ... a constructor that may store new memory in it (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Node { int v; own Node *next; Node(int x) : v(x), next(nullptr) { if (x > 2) next = new Node(x - 1); } ~Node() { delete next; } };
int main() { own Node *a = new Node(5); defer(a) { delete a; } a->next = new Node(2); std::printf("%d\n", a->next->v); return 0; }
