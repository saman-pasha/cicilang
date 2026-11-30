/* THE C LIBRARY'S RESULTS THAT ARE NO NEW MEMORY (1.6.83): a place in an argument's object -- the searches' arrays, the
   tokenizers' strings, the caller's buffers --, the library's own storage, and the handles that closedir, pclose,
   dlclose and freelocale consume. Each plain local that took one was `plain pointer not consumed' */
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <dirent.h>
#include <dlfcn.h>
#include <errno.h>
#include <langinfo.h>
#include <libgen.h>
#include <locale.h>
#include <pwd.h>
#include <search.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <time.h>
#include <unistd.h>
#include <wchar.h>

static int icmp(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }
static int scmp(const void *a, const void *b) { return strcmp(a, b); }

static const int primes[] = {2, 3, 5, 7, 11};
static const int *prime_at(int k) { return bsearch(&k, primes, 5, sizeof(int), icmp); }   /* a place in static storage, returned */

static int searches(void) {
  int keys[] = {1, 2, 3, 5, 8}; int key = 5; size_t n = 5;
  const int *pr = prime_at(7); const int *none = bsearch(&key, NULL, 0, sizeof(int), icmp);
  printf("%d %d\n", (int)(pr - primes), none == NULL);
  int *b = bsearch(&key, keys, 5, sizeof(int), icmp);
  int *f = lfind(&key, keys, &n, sizeof(int), icmp);
  int room[4] = {1, 2}; size_t rn = 2; int k9 = 9;
  int *ls = lsearch(&k9, room, &rn, sizeof(int), icmp);
  printf("%d %d %d %zu\n", (int)(b - keys), (int)(f - keys), (int)(ls - room), rn);
  const char *s = "hello world";
  char *i = index(s, 'o'), *r = rindex(s, 'o');
  const char *m = memmem(s, 11, "wor", 3);
  char *c = strcasestr(s, "WORLD");
  printf("%d %d %d %d\n", (int)(i - s), (int)(r - s), (int)(m - s), (int)(c - s));
  char path[] = "/usr/lib/x.so", path2[] = "/usr/lib/x.so";
  char *bn = basename(path), *dn = dirname(path2);
  printf("%s %s\n", bn, dn);
  return 0;
}

static int tokens(void) {
  char t1[] = "a,b,c"; char *t = strtok(t1, ","); char *u = strtok(NULL, ",");
  char t2[] = "x;y;z"; char *save; char *v = strtok_r(t2, ";", &save); char *w = strtok_r(NULL, ";", &save);
  char t3[] = "p q"; char *pp = t3; char *x = strsep(&pp, " ");
  printf("%s %s %s %s %s %s\n", t, u, v, w, x, pp);
  wchar_t ws[] = L"1 2"; wchar_t *wsave; wchar_t *wt = wcstok(ws, L" ", &wsave);
  printf("%d\n", wt == ws);
  return 0;
}

static int buffers(void) {
  time_t z = 0; struct tm tmv; struct tm *g = gmtime_r(&z, &tmv);
  char tb[32]; char *a = asctime_r(g, tb);
  printf("%d %d %s", g == &tmv, a == tb, a);
  char gb[16]; char *gc = gcvt(2.5, 3, gb);
  printf("%s %d\n", gc, gc == gb);
  char eb[64]; char *er = strerror_r(ENOENT, eb, sizeof eb);
  printf("%s\n", er);
  char cb[4096]; char *cw = getcwd(cb, sizeof cb);
  printf("%d\n", cw == cb);
  char *hc = getcwd(NULL, 0);   /* new memory where the buffer is null */
  printf("%d\n", hc != NULL);
  free(hc);
  char line[16]; FILE *pf = popen("echo piped", "r");
  if (pf) { char *got = fgets(line, sizeof line, pf); printf("%s", got ? got : "none\n"); pclose(pf); }
  return 0;
}

static int storage(void) {
  int *ep = __errno_location(); errno = 3;
  printf("%d\n", *ep);
  struct in_addr ia; ia.s_addr = htonl(0x7f000001);
  char *ip = inet_ntoa(ia);
  printf("%s\n", ip);
  const char *en = strerrorname_np(ENOENT), *sg = sigabbrev_np(SIGINT);
  printf("%s %s\n", en, sg);
  char *l64 = l64a(100);
  printf("%s\n", l64);
  char *cs = nl_langinfo(CODESET);
  printf("%d\n", cs != NULL);
  struct passwd *pw = getpwuid(0);
  printf("%s\n", pw ? pw->pw_name : "none");
  void *root = NULL; char kk[] = "k";
  void *node = tsearch(kk, &root, scmp), *found = tfind(kk, &root, scmp);
  printf("%d\n", node == found);
  tdelete(kk, &root, scmp);
  void *sym = dlsym(RTLD_DEFAULT, "printf");
  printf("%d\n", sym != NULL);
  return 0;
}

static int closers(void) {
  DIR *d = opendir(".");
  if (d) { struct dirent *de = readdir(d); printf("%d\n", de != NULL); closedir(d); }
  void *h = dlopen(NULL, RTLD_NOW);
  if (h) { printf("%d\n", dlsym(h, "printf") != NULL); dlclose(h); }
  locale_t lc = newlocale(LC_ALL_MASK, "C", (locale_t)0);
  if (lc) { printf("%d\n", lc != (locale_t)0); freelocale(lc); }
  return 0;
}

int main(void) {
  return searches() + tokens() + buffers() + storage() + closers();
}
