// ... two links, and an object in the frame (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Node { int v; own Node *next; own Node *prev; Node(int x) : v(x), next(nullptr), prev(nullptr) {} ~Node() { delete next; } };
struct Pair { own int *a; own int *b; Pair() : a(nullptr), b((int *)std::malloc(4)) {} ~Pair() { std::free(a); std::free(b); } };
int main() { Pair p; p.a = (int *)std::malloc(4); std::printf("%d\n", p.a != nullptr); own Node *a = new Node(1); defer(a) { delete a; } a->next = new Node(2); a->next->next = new Node(3); std::printf("%d\n", a->next->next->v); return 0; }
