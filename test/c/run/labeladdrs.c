/* GNU's labels as values (1.6.79): a static table of labels' addresses, a computed goto through it and through a local, and
   labels in blocks that only a goto reaches */
#include <stdio.h>
int run(const unsigned char *code) {
  static void *ops[] = { &&op_inc, &&op_dbl, &&op_end };
  int acc = 0; const unsigned char *pc = code;
  goto *ops[*pc++];
op_inc: acc += 1; goto *ops[*pc++];
op_dbl: acc *= 2; goto *ops[*pc++];
op_end: return acc;
}
int inner(void) {
  void *t = &&in;
  int r = 0;
  goto *t;
  {
    int a = 4;
  in:
    r = 2;
    (void)a;
  }
  return r;
}
int plain(void) {
  int r = 0;
  goto in;
  {
    int a = 4;
  in:
    r = 3;
    (void)a;
  }
  return r;
}
int main(void) {
  unsigned char prog[] = {0, 1, 0, 1, 1, 2};
  void *p = &&here;
  int n = 0;
here:
  n++;
  if (n < 3) goto *p;
  printf("%d %d %d %d %d\n", run(prog), n, p == &&here, inner(), plain());
  return 0;
}
