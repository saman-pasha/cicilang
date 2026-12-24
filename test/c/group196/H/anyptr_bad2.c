/* ... and one that holds freed memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <any.pl>
int main(void) { char *h = strdup("heap"); any<> d = h; free(h); printf("%s\n", any_cast<char *>(d)); return 0; }
