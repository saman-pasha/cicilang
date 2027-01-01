/* A MEMBER DROPPED BY HAND THROUGH A POINTER THAT BORROWS ITS STRUCT (1.6.137): the struct's scope drops it again */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../run/autodrop.pl"
typedef struct two { track<int> t; int n; } two;
int main(void) { two s; two *q = &s; s.t = tracked<int>("s.t", 1); track_int_drop(&q->t); return 0; }
