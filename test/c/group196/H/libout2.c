/* scandir's list freed element by element, the manual page's own loop */
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
int main(void) { struct dirent **l; int n = scandir("/", &l, 0, alphasort); if (n < 0) return 1; printf("%s\n", l[0]->d_name); while (n--) { free(l[n]); } free(l); return 0; }
