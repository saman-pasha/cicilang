/* a place call over a conditional whose arm is new memory: the memory that no path frees is refused still (1.6.98) */
#include <string.h>
#include <stdlib.h>
int main(int argc, char **argv) {
  char *m = malloc(4);
  char *q = 0;
  q = strchr(argc ? q : m, (int)0x79);
  return q ? 0 : 1;
}
