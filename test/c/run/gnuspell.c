/* GCC'S SPELLINGS AND EXTENSIONS (1.6.83): `__thread' at file scope, static, and in a block, as C11's _Thread_local; a
   transparent union by its tag and by a typedef, which an argument of any of its members' types passes, the C library's
   `__SOCKADDR_ARG' among them; and the spellings beside them -- __extension__, __signed__, __const, __restrict,
   __typeof__, __alignof__, zero-length arrays, an empty struct, sizeof of void and of a function, '\e' */
#define _GNU_SOURCE
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

struct Z { int n; int data[0]; };
struct E { };
union TU { int *ip; long *lp; } __attribute__((transparent_union));
typedef union { int *ip; const char *cp; } __attribute__((transparent_union)) arg_t;
static int take(union TU u) { return *u.ip; }
static int first(arg_t a) { return a.cp[0]; }
struct A { int a; struct { int b[4]; } in[3]; };

__thread int tv = 5;
static __thread int counter;
static int bump(void) { static __thread int local = 10; return ++local + ++counter; }

int main(void) {
  __extension__ long long ll = 1LL << 40;
  __signed__ char sc = -3; __const int ci = 4; int * __restrict rp = 0; (void)rp;
  __typeof__(ci) tci = 6;
  int x = 7; long y = 9;
  printf("%zu %zu %zu %zu %d %d %d\n", sizeof(struct Z), sizeof(struct E), sizeof(void), sizeof(main), take(&x), take(&y), (int)__alignof__(ll));
  printf("%d %d\n", first("go"), first(&x) == 7);
  printf("%zu %d %d %d %lld\n", offsetof(struct A, in[2].b[1]), sc, ci, tci, ll);
  printf("%s %s %d\n", __FUNCTION__, __PRETTY_FUNCTION__, '\e');
  __asm__ __volatile__("" ::: "memory");
  tv += 1;
  printf("%d %d %d\n", tv, bump(), bump());
  int sv[2];
  int r = socketpair(AF_UNIX, SOCK_STREAM, 0, sv);
  struct sockaddr_un un; memset(&un, 0, sizeof un); socklen_t len = sizeof un;
  int g = getsockname(sv[0], (struct sockaddr *)&un, &len);
  ssize_t n = send(sv[0], "hi", 2, 0); char buf[4] = {0}; ssize_t m = recv(sv[1], buf, sizeof buf, 0);
  printf("%d %d %d %zd %zd %s\n", r, g, un.sun_family == AF_UNIX, n, m, buf);
  close(sv[0]); close(sv[1]);
  return 0;
}
