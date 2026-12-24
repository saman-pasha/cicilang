#include <stdio.h>
struct P { int x, y; };
typedef int I3[]; typedef char S[]; S g1 = {"abc"}; S g2 = "defg"; char *pg = (S){"hij"}; int gn = sizeof (int[]){1, 2, 3}; enum { K = sizeof (char[]){"abcd"} };
int main(void) {
  S l1 = {"lmno"}; char *q = (S){"pqrst"};
  printf("%zu %zu %s %zu %s\n", sizeof g1, sizeof g2, pg, sizeof l1, q);
  printf("%zu %zu %zu %zu %d %d\n", sizeof (int[]){1, 2}, sizeof (struct P){1, 2}.x, sizeof (struct P){1, 2}, sizeof (I3){1, 2, 3, 4}, gn, K);
  printf("%d %d %d\n", ++(int){3}, --(struct P){5, 6}.y, ++(int[]){1, 2, 3}[1]);
  int k = 2; printf("%zu %d\n", sizeof (int){k++}, k); printf("%zu\n", sizeof(int) * 2 + sizeof (short){1} - sizeof(char)); int a[sizeof (int[]){1, 2, 3, 4}]; printf("%zu\n", sizeof a);
  if (sizeof (int[]){1, 2} > 4) puts("yes"); return (int) sizeof (int[2]){0} - 8;
}
typedef const int CA[]; typedef int M2[][2]; typedef I3 *PI; CA ca = {1, 2, 3}; M2 m2 = {{1, 2}, {3, 4}, {5, 6}}; extern I3 later; I3 later = {9, 8}; static I3 tent; I3 two1 = {1}, two2 = {1, 2, 3}; I3 dsg = {[4] = 1};
int chk[sizeof ca == 12 && sizeof m2 == 24 && sizeof later == 8 && sizeof two1 == 4 && sizeof two2 == 12 && sizeof dsg == 20 ? 1 : -1]; static I3 tent = {1, 2, 3, 4, 5}; int chk2[sizeof tent == 20 ? 1 : -1];
int f(I3 p) { static I3 s = {1, 2}; return p[0] + s[1] + sizeof s; }
