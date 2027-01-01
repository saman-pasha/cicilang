/* A MACRO'S NAME IN A C TEXT, A DCG MACRO'S ARGUMENT TAKEN UNREAD, A CONSTANT EXPRESSION AMONG A TYPE MACRO'S ARGUMENTS (1.6.214) */
#include <stdio.h>
#include <limits.h>
#include <errno.h>
#include "ctextmac.pl"
#define MINE(X, L) ((X) * 2 + (L))
#define len 9
enum { N = 3 };
int main(void) {
    int x = 5, *p = &x, n = 0; nul(p); low(x); printf("%d %d %d\n", p == 0, x == INT_MIN, errno == EINVAL); mine(x); printf("%d\n", x);
    twice(ar<int, (3 > 2) + N> a; n += (int)(sizeof a.a / sizeof(int))); printf("%d\n", n); twice(int k = n; n = k + 1); printf("%d\n", n);
    ar<char, N * 2> c; printf("%zu %zu\n", sizeof c, sizeof(ar<char, 6>)); return 0;
}
