/* A STREAM THAT POPEN GAVE, NEVER CLOSED (1.6.83): pclose consumes it */
#include <stdio.h>
int main(void) { FILE *p = popen("true", "r"); return p == 0; }
