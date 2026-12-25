// functions whose parameters are of typedefs, in the words of what they are not (1.6.214)
#include <stdint.h>
typedef struct node { int key; struct node *next; } node;
int less(const node *a, const node *b); node *mk(int); void two(node *, int32_t); int plain(int);
int f(node *n) {
  int t = less->key; t = less.key; t = less; n = less; t = -less; t = less * 2; t = less < 3; t = mk->key; t = two.x; t = plain->x;
  int (*p)(const node *, const node *) = mk; p = two; two = 0; less++; t = less[0]; t = *less; t = &less; if (less == mk) t = 1; two(n) + 1; p->key; (*p).key; return less; }
