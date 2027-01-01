#include <stdio.h>
typedef unsigned long word;
typedef unsigned long word __attribute__((aligned(sizeof(word))));
typedef unsigned int half __attribute__((aligned(2 * sizeof(word))));
struct s { char c; word w[(sizeof(double) + sizeof(word) - 1) / sizeof(word) + 1]; half h; };
int main(void) { printf("%zu %zu %zu %zu\n", sizeof(struct s), _Alignof(word), _Alignof(half), _Alignof(struct s)); return 0; }
