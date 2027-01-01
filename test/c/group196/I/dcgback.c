/* refused by name: a DCG macro whose result is an argument unread (1.6.214) */
#include <stdio.h>
#include "dcgback.pl"
int main(void) { int x = 3; rep(printf("%d\n", x)); return 0; }
