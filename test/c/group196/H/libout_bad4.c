/* scandir's list never freed: taken, a leak */
#include <dirent.h>
#include <stdio.h>
int main(void) { struct dirent **l; int n = scandir("/", &l, 0, alphasort); printf("%d\n", n > 0); if (n > 0) printf("%s\n", l[0]->d_name); return 0; }
