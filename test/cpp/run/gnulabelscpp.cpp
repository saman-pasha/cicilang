// GNU's case ranges and labels as values in C++ (1.6.79): an enumeration's range, a short and a long range, a dispatch
// table, a goto over a declaration with no initializer into a block, and one whose initialization is in scope at both ends
#include <cstdio>
enum class K { a = 1, b = 7, c = 20 };
int kind(K k) {
  switch (k) {
  case K::a ... K::b: return 1;
  case K::c: return 2;
  }
  return 0;
}
int cls(long c) {
  switch (c) {
  case 0 ... 9: return 1;
  case 10 ... 100000: return 2;
  default: return 0;
  }
}
int run(const unsigned char *code) {
  static void *ops[] = { &&op_inc, &&op_dbl, &&op_end };
  int acc = 0; const unsigned char *pc = code;
  goto *ops[*pc++];
op_inc: acc += 1; goto *ops[*pc++];
op_dbl: acc *= 2; goto *ops[*pc++];
op_end: return acc;
}
int over() {
  int r = 0;
  goto in;
  {
    int a;
  in:
    a = 5;
    r = a;
  }
  return r;
}
int twice() {
  int x = 1;
  int n = 0;
top:
  n += x;
  if (n < 3) goto top;
  return n;
}
int main() {
  unsigned char prog[] = {0, 0, 1, 1, 0, 2};
  std::printf("%d %d %d %d %d %d %d %d\n", kind(K::b), kind(K::c), cls(3), cls(77777), cls(-1), run(prog), over(), twice());
  return 0;
}
