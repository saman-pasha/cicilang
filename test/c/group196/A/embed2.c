/* ... and their values: clang::offset, a macro, white space, --embed-dir='s directory, no -I's (1.6.218) */
#include <stdio.h>
#define N 1 + 1
#define L limit(N)
#define PRE 7,
int a[] = {
#embed "emb1.txt" clang::offset(1)
};
int b[] = {
#embed "emb1.txt" __prefix__(PRE) L __suffix__(, 9) clang::offset(1)
};
int c[] = { 5,
#embed "emb1.txt" clang::offset(9) prefix(1) if_empty(3, 4)
};
int d[] = {
#embed <emb2.txt>
};
#if __has_embed("emb1.txt" limit(0)) == 2 && __has_embed("emb1.txt" clang::offset(4)) == 2 && __has_embed("emb1.txt" clang::offset(3)) == 1
#define E1 1
#endif
#if !__has_embed("emb1.txt" foo(1)) && __has_embed(<emb2.txt> limit(2)) == 1 && !__has_embed(<emb1.txt>)
#define E2 1
#endif
int main(void) {
  for (unsigned i = 0; i < sizeof a / sizeof *a; i++) printf("%d ", a[i]);
  for (unsigned i = 0; i < sizeof b / sizeof *b; i++) printf("%d ", b[i]);
  for (unsigned i = 0; i < sizeof c / sizeof *c; i++) printf("%d ", c[i]);
  for (unsigned i = 0; i < sizeof d / sizeof *d; i++) printf("%d ", d[i]);
  printf("%d\n", E1 + E2);
  return 0;
}
