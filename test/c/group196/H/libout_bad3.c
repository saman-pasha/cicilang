/* getpwnam_r's result, a place in a local record, stored in a global: read after its function */
#include <pwd.h>
#include <stdio.h>
#include <string.h>
static struct passwd *g;
static void who(void) { struct passwd pw, *res = 0; char b[1024]; getpwnam_r("root", &pw, b, sizeof b, &res); g = res; }
static int clobber(void) { volatile char a[2048]; memset((char *)a, 7, sizeof a); return a[3]; }
int main(void) { who(); int c = clobber(); printf("%d %d %d\n", g != 0, c, g->pw_uid == 0); return 0; }
