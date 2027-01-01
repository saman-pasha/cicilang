#include <stdlib.h>
static int tab[4], *gp = tab;
void freed(void) { free(gp++); }
int main(void) { return 0; }
