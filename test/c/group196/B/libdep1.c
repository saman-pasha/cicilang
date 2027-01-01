#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>
#include <malloc.h>
int main(void) { char b[20] = "aXXXXXX"; mktemp(b); char *t = tempnam(0, 0); struct mallinfo m = mallinfo(); free(t); return m.arena; }
