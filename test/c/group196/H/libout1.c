/* the reentrant reads of the databases: the record and its strings while the buffer lives; mbsrtowcs's place; argz's block freed */
#define _GNU_SOURCE
#include <argz.h>
#include <pwd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>
static int uid(const char *n) { struct passwd pw, *res = 0; char b[1024]; if (getpwnam_r(n, &pw, b, sizeof b, &res) != 0 || !res) return -1; printf("%s\n", res->pw_name); return (int)pw.pw_uid; }
static int wide(const char *s) { wchar_t w[8]; const char *p = s; mbstate_t st; memset(&st, 0, sizeof st); size_t n = mbsrtowcs(w, &p, 8, &st); return (int)n + (p == 0); }
static int args(void) { char *z = 0; size_t n = 0; if (argz_create_sep("a:b", ':', &z, &n)) return 1; char *e = argz_next(z, n, 0); printf("%s %zu\n", e, n); free(z); return 0; }
int main(void) { printf("%d\n", uid("root")); printf("%d\n", wide("abc")); return args(); }
