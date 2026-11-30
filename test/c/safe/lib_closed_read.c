/* A DIRECTORY READ AFTER ITS CLOSEDIR (1.6.83) */
#include <dirent.h>
int main(void) { DIR *d = opendir("."); if (!d) return 1; closedir(d); return readdir(d) != 0; }
