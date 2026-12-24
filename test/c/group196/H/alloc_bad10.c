/* an enumerator tested the wrong way round */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
enum st { OK, NOMEM }; static enum st make(char **out) { *out = malloc(4); if (*out == NULL) return NOMEM; (*out)[0] = 65; return OK; }
int main(void) { char *q; if (make(&q) == OK) return 1; return 0; }
