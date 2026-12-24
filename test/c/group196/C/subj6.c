__attribute__((packed)) int a, *b; __attribute__((packed)) static int c = 1, d; int e __attribute__((packed)), f;
__attribute__((packed)) typedef int T1, *T2; void g(int x __attribute__((packed)), __attribute__((packed)) int y);
struct S { __attribute__((packed)) int m; int n __attribute__((packed)); char c __attribute__((packed)), d __attribute__((packed)); __attribute__((packed)) char h, i;  int (*fp)(void) __attribute__((packed)); __attribute__((packed)) int j, k; };
void h2() { __attribute__((packed)) int l, m; int o __attribute__((packed)); for (int q __attribute__((packed)) = 0; q < 1; q++) ; }
