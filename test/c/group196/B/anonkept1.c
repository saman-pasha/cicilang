#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <sys/types.h>
#include <signal.h>
#include <pthread.h>
typedef struct { float x, y; } vec2; typedef struct { float x, y; } size2; typedef vec2 point; typedef union { int i; float f; } num; typedef union { int i; float f; } num2;
static vec2 add(vec2 a, vec2 b) { vec2 r = { a.x + b.x, a.y + b.y }; return r; } static float area(size2 s) { return s.x * s.y; }
typedef struct { vec2 pos; size2 dim; } rect; static rect mk(vec2 p, size2 s) { rect r = { p, s }; r.pos = add(p, p); return (rect){ .pos = r.pos, .dim = s }; }
typedef struct { int k; } K1, *K1p; typedef struct { int k; } K2, *K2p; static K1p f1(K1p a, K2p b) { K1 *c = a; a = c; return a; } static K1 kk[2]; static K1p f2(void) { return kk; }
static num n1(int i) { num n; n.i = i; num2 m = { 3 }; n.f = m.f; return n; } static div_t dv(int a) { div_t d = div(a, 3); return d; } static void fp(void (*f)(K1 *), K1 *k) { f(k); } static void g1(K1 *k) { k->k = 9; }
int main(void) { vec2 a = { 1, 2 }; point p = a; a = p; vec2 *q = &p; point *q2 = q; size2 s = { 3, 4 }; rect r = mk(p, s); K1 k = { 1 }; K1p kp = &k; K2p k2 = (K2p)kp; fp(g1, &k);
  printf("%g %g %g %d %d %d %g %d\n", r.pos.x, area(r.dim), q2->y, f1(kp, k2)->k, n1(4).i == 0, dv(10).rem, (double)(1 ? a : p).x, f2() == kk); pthread_mutex_t mu = PTHREAD_MUTEX_INITIALIZER; pthread_mutex_t *mp = &mu; (void)mp; sigset_t st; sigemptyset(&st); return 0; }
