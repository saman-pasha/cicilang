#include <stddef.h>
typedef struct { int a, b; } P;
static int sfn(int a) { return a; }
static int used(int a, int b) { return a; }
extern int ext(int);
int main(int argc, char **argv) {
  int u = 1, v, *w = &v; static int st; P p; int arr[3];
  int set; set = 3; set += 2; set++;
  typedef int TT; enum E { E1 } en; extern int blk;
  for (int i = 0, j = 0; i < 3; i++) { int in = i; int k = 2; k = 3; }
  if (argc) { int z = 0; (void)sizeof(z); } else { int y = 0; y = ext(y); }
  lab: ;
  int q __attribute__((unused)) = 1; 
  volatile int vo = 1; vo = 2;
  return used(1, 2) + *w;
}
