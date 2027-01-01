/* a library function in no table that writes a place in an argument: getpwnam_r's result into a dead buffer */
#include <pwd.h>
#include <stdio.h>
#include <string.h>
static struct passwd *who(void) { struct passwd pw, *res = 0; char b[1024]; getpwnam_r("root", &pw, b, sizeof b, &res); return res; }
static int clobber(void) { volatile char a[2048]; memset((char *)a, 7, sizeof a); return a[3]; }
int main(void) { struct passwd *p = who(); int c = clobber(); printf("%d %d\n", p != 0, c); return 0; }
