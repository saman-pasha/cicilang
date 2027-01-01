/* 1.6.196: a switch's labels in the statements nested in its body, C17 6.8.4.2: Duff's device, branches, loops and blocks */
int printf(const char *, ...);
int duff(int c) { int n = 0, k = (c + 3) / 4; switch (c % 4) { case 0: do { n++; case 3: n++; case 2: n++; case 1: n++; } while (--k > 0); } return n; }
int f(int x) { switch (x) { if (0) { case 1: return 10; } else { case 2: return 20; } for (;;) { case 3: return 30; } default: { case 4: return 40; } } return 0; }
int main(void) { for (int i = 1; i < 10; i++) printf("%d ", duff(i)); printf("\n%d %d %d %d %d\n", f(1), f(2), f(3), f(4), f(5));
  switch (5) { { case 5: printf("ok\n"); } } switch (4) { while (1) { case 4: printf("ok4\n"); break; } } return 0; }
