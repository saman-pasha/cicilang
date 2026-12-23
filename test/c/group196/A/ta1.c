#include <stdio.h>
#include <stdint.h>
typedef uint64_t word;
word a;
struct s1 { char c; word w; };
typedef uint64_t word __attribute__((aligned(16)));
word b;
struct s2 { char c; word w; };
static int f(word x, word *p) { word l = x; return (int) (l + *p) + (_Alignof(l) == 16); }
typedef uint64_t word;
word c;
typedef int i4 __attribute__((aligned(2))); struct p1 { char c; i4 w; }; typedef int i4; struct p2 { char c; i4 w; };
int g(word); int g(word x) { return 0; }
int main(void) { printf("%zu %zu %zu %zu %zu %zu %d %zu %zu\n", _Alignof(a), _Alignof(b), _Alignof(c), sizeof(struct s1), sizeof(struct s2), _Alignof(word), f(3, &b), sizeof(struct p1), sizeof(struct p2)); return (word) 0; }
