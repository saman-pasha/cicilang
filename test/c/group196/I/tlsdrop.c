/* a thread's objects that own: made of their values in each thread that names them, dropped at its end, the last made first (1.6.214) */
#include "../../run/autodrop.pl"
#include <vector.pl>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
_Thread_local vector<int> v = [int; 7, 8];
_Thread_local track<int> a;
_Thread_local track<int> b[2];
static track<int> g;
static int f(int x) { static _Thread_local vector<int> w = [int; 1, 2, 3]; push(w, x); return (int)len(w); }
static int t(int x) { static _Thread_local track<int> s; static track<int> z; if (!s.val) s = tracked<int>("s", 3); if (!z.val) z = tracked<int>("z", 3); s.val += x + z.val; return s.val; }
static void *th(void *p) {
    a = tracked<int>("a", 1); printf("th %s %d\n", (char *)p, a.val);
    if (*(char *)p == '2') { b[1] = tracked<int>("b1", 1); b[0] = tracked<int>("b0", 1); }
    push(v, 1); f(1); printf("%d %d %d\n", t(2), (int)len(v), f(2)); printf("end\n"); return 0;
}
int main(void) {
    pthread_t t1; g = tracked<int>("g", 2); push(v, 1); push(v, 2); f(5);
    pthread_create(&t1, 0, th, "1"); pthread_join(t1, 0); pthread_create(&t1, 0, th, "2"); pthread_join(t1, 0);
    printf("%d %d %d\n", t(1), (int)len(v), f(1)); return 0;
}
