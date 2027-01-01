/* a static local record with an own field of the program's */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
static const char *name(const char *s) { static struct buf b; if (s) { free(b.data); b.data = strdup(s); b.n++; } return b.data ? "some" : "none"; }
static int rows(int i, const char *s) { static struct buf r[3]; r[i].data = strdup(s); r[i].n += i; printf("%s ", r[i].data); return r[i].n; }
int main(void) { puts(name(NULL)); puts(name("ab")); puts(name("cd")); printf("%d\n", rows(1, "x")); printf("%d\n", rows(1, "y")); printf("%d\n", rows(2, "z")); return 0; }
