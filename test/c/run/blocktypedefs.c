// a block's typedef with an alignment, and GNU's attributes before a label's name (1.6.169): each was no item that the reader
// took -- the typedef's declarators had one variable's name twice, and the label's statement began with `__attribute__'
#include <stdio.h>
#include <stddef.h>
typedef double fd __attribute__((aligned(32)));
static int count(int n) {
  int k = 0;
  __attribute__((unused)) again: k++;
  if (k < n) goto again;
  return k;
}
int main(void) {
  typedef float v3[3] __attribute__((aligned(32)));
  typedef int ai __attribute__((aligned(8)));
  typedef __attribute__((aligned(16))) char c16;
  typedef struct { char c; ai i; } rec;
  v3 x = { 1, 2, 3 }; ai y = 4; c16 z = 5; fd w = 6; rec r = { 7, 8 };
  printf("%zu %zu %zu %zu\n", _Alignof(v3), _Alignof(ai), _Alignof(c16), _Alignof(fd));
  printf("%zu %zu %zu\n", sizeof(rec), offsetof(rec, i), _Alignof(rec));
  printf("%d %d %d %d %d\n", (int)x[2], y, z, (int)w, r.i);
  printf("%d\n", (int)(((size_t)&x % 32) + ((size_t)&z % 16) + ((size_t)&w % 32)));
  __attribute__((unused)) out: ;
  {
    typedef long ai __attribute__((aligned(16)));
    printf("%zu %zu\n", _Alignof(ai), sizeof(ai));
  }
  printf("%zu %d\n", _Alignof(ai), count(3));
  return 0;
}
