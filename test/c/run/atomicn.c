/* GCC's __atomic_compare_exchange_n (1.6.164): the strong and the weak forms, a success and a failure, over a char, an int, a
   long long and a pointer, the expected value written back on a failure, the desired value converted, and the result's type */
#include <stdio.h>
static char c = 'a';
static int i = 5;
static long long q = 1LL << 40;
static int tab[2];
static int *p = &tab[0];
int main(void) {
    char ec = 'a'; int ei = 4; long long eq = 1LL << 40; int *ep = &tab[1];
    int r1 = __atomic_compare_exchange_n(&c, &ec, 'b', 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
    int r2 = __atomic_compare_exchange_n(&i, &ei, 9, 0, __ATOMIC_ACQ_REL, __ATOMIC_ACQUIRE);
    int r3 = __atomic_compare_exchange_n(&i, &ei, 9.7, 0, __ATOMIC_SEQ_CST, __ATOMIC_RELAXED);
    int r4 = __atomic_compare_exchange_n(&q, &eq, 7, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
    int r5 = __atomic_compare_exchange_n(&p, &ep, &tab[1], 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
    int r6 = __atomic_compare_exchange_n(&p, &ep, &tab[1], 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
    int r7 = 0, tries = 0; int e7 = 9;
    while (!(r7 = __atomic_compare_exchange_n(&i, &e7, 11, 1, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST)) && tries < 100) tries++;
    printf("%d %c %c\n", r1, c, ec);
    printf("%d %d %d\n", r2, i == 11 ? 9 : i, ei);
    printf("%d %d\n", r3, ei);
    printf("%d %lld %lld\n", r4, q, eq);
    printf("%d %d %d\n", r5, (int)(p - tab), (int)(ep - tab));
    printf("%d %d\n", r6, (int)(p - tab));
    printf("%d %d %zu\n", r7, i, sizeof __atomic_compare_exchange_n(&i, &e7, 1, 0, 5, 5));
    return 0;
}
