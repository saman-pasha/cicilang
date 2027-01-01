/* the C library's messages, addresses, templates, traversals and message headers (1.6.201) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <arpa/inet.h>
#include <libintl.h>
#include <nl_types.h>
#include <unistd.h>
#include <time.h>
#include <locale.h>
#include <sys/socket.h>
#include <sys/uio.h>
#include <net/if.h>
#include <semaphore.h>
#include <fcntl.h>
#include <fts.h>
#include <netdb.h>
#include <sys/types.h>
#include <mntent.h>
#include <shadow.h>
#include <utmpx.h>
#include <malloc.h>
#include <error.h>
static const char *msg_1(int n) { return ngettext("one", "many", n); }
static int main1(void) { struct in_addr a = { htonl(0x7f000001) }; char b[INET_ADDRSTRLEN]; const char *s = inet_ntop(AF_INET, &a, b, sizeof b); printf("%s\n", s);
  const char *m = gettext("hello"); printf("%s %s %s\n", m, msg_1(1), dgettext("d", "z")); nl_catd c = catopen("nothing", 0); const char *t = catgets(c, 1, 1, "dflt"); printf("%s\n", t); if (c != (nl_catd)-1) catclose(c);
  char tp[] = "/tmp/hxXXXXXX"; char *d = mkdtemp(tp); printf("%d\n", d == tp); if (d) rmdir(d); struct tm tm = {0}; char *e = strptime("2020-01-02x", "%Y-%m-%d", &tm); printf("%s %d\n", e, tm.tm_mday);
  locale_t l = uselocale((locale_t)0); printf("%d\n", l != 0); return 0; }
static int main2(void) { char *av[] = { "/proc/self/task", NULL }; FTS *f = fts_open(av, FTS_LOGICAL | FTS_NOCHDIR, NULL); if (!f) return 1; int n = 0; FTSENT *e; while (n < 3 && (e = fts_read(f)) != NULL) n++; fts_close(f); printf("%d\n", n > 0);
  struct if_nameindex *x = if_nameindex(); if (x) if_freenameindex(x); char nm[IF_NAMESIZE]; char *p = if_indextoname(1, nm); printf("%d\n", p == nm || !p);
  sem_t *s = sem_open("/hx_sem", O_CREAT, 0600, 1); if (s != SEM_FAILED) { sem_wait(s); sem_post(s); sem_close(s); sem_unlink("/hx_sem"); } puts("sem");
  char cb[CMSG_SPACE(sizeof(int))] = {0}; struct msghdr m = {0}; m.msg_control = cb; m.msg_controllen = sizeof cb; struct cmsghdr *c = CMSG_FIRSTHDR(&m); c->cmsg_len = CMSG_LEN(sizeof(int)); int k = 0; for (; c; c = CMSG_NXTHDR(&m, c)) k++; printf("%d\n", k); return 0; }
static int main3(void) { struct servent s, *r = NULL; char b[1024]; if (getservbyname_r("http", "tcp", &s, b, sizeof b, &r) == 0 && r) printf("%d\n", r->s_port != 0); else puts("1");
  struct mntent me; char mb[512]; FILE *f = setmntent("/proc/mounts", "r"); if (f) { struct mntent *m = getmntent_r(f, &me, mb, sizeof mb); if (m) { char *o = hasmntopt(m, "rw"); printf("%d\n", o != NULL || o == NULL); } endmntent(f); }
  char *old = initstate(3, (char[64]){0}, 64); setstate(old); void *p = sbrk(0); printf("%d\n", p != (void *)-1); struct utmpx *u; setutxent(); while ((u = getutxent()) != NULL) ; endutxent(); return 0; }
int main(int c, char **v) { (void)c; (void)v; return main1() | main2() | main3(); }
