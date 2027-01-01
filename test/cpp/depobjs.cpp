__attribute__((deprecated)) int b3 = 2;
int a5 = 1, __attribute__((deprecated)) b5 = 2;
int b6 __attribute__((deprecated)) = 3;
namespace n { __attribute__((deprecated)) int b7 = 4; }
extern int b8 __attribute__((deprecated("use b9")));
int b8 = 5;
typedef int TD __attribute__((deprecated));
static __attribute__((deprecated)) int *b10 = nullptr;
int main() {
  __attribute__((deprecated)) int l1 = 1;
  static int l2 __attribute__((deprecated)) = 2;
  int l3 = 3, __attribute__((deprecated)) l4 = 4;
  __attribute__((deprecated)) void (*lp)(void) = 0;
  if (lp) lp();
  return b3 + b5 + b6 + n::b7 + b8 + l1 + l2 + l3 + l4 + (b10 ? 1 : 0);
}
