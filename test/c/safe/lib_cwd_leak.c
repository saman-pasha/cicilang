/* GETCWD OF A NULL BUFFER ANSWERS NEW MEMORY (1.6.83): it must be freed */
#include <unistd.h>
int main(void) { char *c = getcwd(0, 0); return c == 0; }
