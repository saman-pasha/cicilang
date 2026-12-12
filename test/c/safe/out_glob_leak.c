/* glob fills the caller's record with the paths, which globfree frees (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <glob.h>
int main(void) { glob_t g; if (glob("/etc/host*", 0, NULL, &g) != 0) return 1; printf("%d\n", g.gl_pathc > 0); return 0; }
