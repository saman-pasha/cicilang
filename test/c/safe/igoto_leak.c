/* NEW MEMORY THAT ONE ROAD OF A COMPUTED GOTO LEAVES (1.6.83; 1.6.79's copy YA12): goto *t[i] goes to each label whose
   address the function takes, and the road to b returns with p never freed */
#include <stdlib.h>
int f(int i) {
  static void *t[] = { &&a, &&b };
  char *p = malloc(4);
  if (!p) return 2;
  goto *t[i & 1];
a:
  free(p);
  return 0;
b:
  return 1;
}
int main(void) { return f(0); }
