// 1.6.214: ... their tags written, their enumerators
extern "C" int printf(const char *, ...);
namespace a { typedef struct Node { int v; struct Node *next; } NodeT; typedef enum Col { r, g } ColT; int f(NodeT n) { return n.v; } int f(ColT c) { return c + 10; } int len(NodeT *n) { int k = 0; for (; n; n = n->next) ++k; return k; } }
namespace b { typedef struct Node { char c[3]; } NodeT; typedef enum Col { x, r = 7 } ColT; int f(NodeT n) { return n.c[1]; } int f(ColT c) { return c + 20; } typedef NodeT Two[2]; }
typedef struct Node { double d; } NodeT; int f(NodeT n) { return (int) n.d; }
int main() { a::NodeT n{1, nullptr}; struct a::Node m{2, &n}; b::NodeT q{{1, 2, 3}}; NodeT z{4.5}; b::Two t = {{{1, 5, 1}}, {{6, 7, 8}}}; printf("%d %d %d %d %d %d\n", f(n), f(m), f(q), f(z), len(&m), f(t[1])); printf("%d %d %zu %zu %zu\n", f(a::g), f(b::r), sizeof(a::NodeT), sizeof(b::Node), sizeof(Node)); }
