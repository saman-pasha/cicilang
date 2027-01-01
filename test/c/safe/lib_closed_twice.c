/* A DIRECTORY CLOSED TWICE (1.6.83): closedir frees what opendir gave, as fclose frees a stream */
#include <dirent.h>
int main(void) { DIR *d = opendir("."); if (!d) return 1; closedir(d); closedir(d); return 0; }
