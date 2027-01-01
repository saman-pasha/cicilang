extern "C" int printf(const char *, ...);
int f() { printf("f "); return 1; }
enum { A = (double)0 && 1, B = (double)0 || 0, C = !(double)0, D = (double)0 ? 1 : 2, E = (double)2 && 1, F = !(double)2, G = (float)0 ? 3 : 4, H = (bool)(double)0, I = (bool)0.5, J = -(double)0 ? 1 : 2, K = (int)(double)3 + 1, L = (double)7 / 2 > 3, M = (float)16777217 == 16777217, N = (int)((double)7 / 2 * 2), O = (double)3 < 4, P = (double)5 > 4.5, Q = (long double)3 >= 3, R = (float)0.1 == 0.1, S = (float)0.1 == 0.1f, T = 1 ? (double)2 == 2 : 0 };
int g1 = (double)0 && 1, g2 = (double)0 || 0, g3 = !(double)0, g4 = (double)0 ? 1 : 2, g5 = (double)3 != 3, g6 = (float)16777217 == 16777217, g7 = (double)9007199254740993 == 9007199254740993, g8 = (float)0.1 == 0.1;
int main() {
  printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", A, B, C, D, E, F, G, H, I, J, K, L, M, N, O, P, Q, R, S, T);
  printf("%d %d %d %d %d %d %d %d\n", g1, g2, g3, g4, g5, g6, g7, g8);
  if ((double)0) printf("t1 "); else printf("f1 "); if ((float)0 == 0) printf("t2 "); else printf("f2 "); if (!(double)0) printf("t3 "); else printf("f3 ");
  while ((double)0) { printf("w "); break; } for (; (float)0;) { printf("for "); break; } do printf("do "); while ((double)0);
  printf("%d %d %d ", (double)0 ? 1 : 2, (double)0 && f(), (double)1 || f()); printf("%d %d\n", (double)0 || f(), (float)2 && f());
  switch ((int)(double)2) { case (int)(double)2: printf("s2 "); break; default: printf("sd "); } int a[(double)2 == 2 ? 3 : 5]; printf("%d ", (int)(sizeof a / sizeof *a)); static int st = (double)0 || 0; printf("%d ", st);
  struct { int b : (double)1 == 1 ? 3 : 5; } s = {3}; s.b += 2; printf("%d ", s.b); static_assert((double)1 == 1, "x"); char c[(float)2 > 1 ? 2 : 1]; printf("%d\n", (int)sizeof c);
  const double d = 0; const int i3 = 3; printf("%d %d %d\n", d ? 1 : 2, (double)i3 == i3, d == 0); if (d) printf("t4 "); else printf("f4 "); if (0.0) printf("t5 "); else printf("f5 "); if (-0.0) printf("t6 "); else printf("f6 "); if (0.0f + 0) printf("t7\n"); else printf("f7\n"); return 0; }
