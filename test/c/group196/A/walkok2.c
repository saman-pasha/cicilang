int f7(int x) { asm goto("nop" : : : : l); return x; l: return 1 }
struct P { int a, b; };
int f8(int n) { n = _Alignof(struct P) + sizeof(struct P); return n }
int f9(int x) { return _Generic((x), struct P *: 2, int: 1, default: 3) }
