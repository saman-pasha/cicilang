/* the C library's functions of glibc that no table named: what they answer, what they fill and what closes it (1.6.201) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <argz.h>
#include <dirent.h>
#include <pwd.h>
#include <pthread.h>
#include <threads.h>
#include <unistd.h>
static int main1(void) { char *z = NULL; size_t n = 0; if (argz_add(&z, &n, "a") != 0) return 1; if (argz_add(&z, &n, "bc") != 0) { free(z); return 1; }
  for (char *e = argz_next(z, n, NULL); e; e = argz_next(z, n, e)) printf("%s ", e); printf("%zu\n", n); free(z);
  char *s; size_t m; if (argz_create_sep("x:y:z", ':', &s, &m) == 0) { argz_stringify(s, m, '-'); printf("%s\n", s); free(s); } return 0; }
static int nodot_2(const struct dirent *d) { return d->d_name[0] != '.'; }
static int main2(void) { struct dirent **l; int n = scandir("/proc/self/fdinfo/..", &l, nodot_2, alphasort); if (n < 0) { puts("none"); return 0; } int k = 0; while (n--) { k += l[n]->d_name[0] != 0; free(l[n]); } free(l); printf("%d\n", k > 0); return 0; }
static int uid_3(const char *n) { struct passwd pw, *res = NULL; char b[1024]; if (getpwnam_r(n, &pw, b, sizeof b, &res) != 0 || !res) return -1; return (int)res->pw_uid + (int)strlen(pw.pw_name) - 4; }
static struct passwd spw_3; static int su_3(const char *n) { char b[1024]; struct passwd *r; if (getpwnam_r(n, &spw_3, b, sizeof b, &r) || !r) return -1; return (int)spw_3.pw_uid; }
static char *home_3(char *b, size_t n) { static struct passwd p; struct passwd *r; if (getpwuid_r(0, &p, b, n, &r) != 0 || r == NULL) return NULL; return r->pw_dir; }
static int main3(void) { char b[512]; char *h = home_3(b, sizeof b); printf("%d %d %d\n", uid_3("root"), su_3("root"), h != NULL); return 0; }
static pthread_key_t k_4; static pthread_once_t o = PTHREAD_ONCE_INIT; static void mk_4(void) { pthread_key_create(&k_4, free); }
static void buf2_4(void) { pthread_once(&o, mk_4); char *p = pthread_getspecific(k_4); if (p) puts(p); }
static int main4(void) { char *a = pthread_getspecific(k_4); printf("%d\n", a != NULL); buf2_4(); void *q = pthread_getspecific(k_4); pthread_setspecific(k_4, NULL); free(q); return 0; }
static int main5(void) { char t[] = "/tmp/hyXXXXXX"; int fd = mkstemp(t); if (fd < 0) return 1; FILE *f = fdopen(fd, "w"); if (!f) return 1; fputs("ab", f); FILE *g = freopen(t, "r", f); if (!g) return 1; int c = fgetc(g); fclose(g); unlink(t); printf("%c\n", c);
  if (freopen("/dev/null", "r", stdin) == NULL) return 1; FILE *h = fopen("/dev/null", "r"); if (!h) return 1; h = freopen("/dev/null", "w", h); if (h) fclose(h); return 0; }
int main(int c, char **v) { (void)c; (void)v; return main1() | main2() | main3() | main4() | main5(); }
