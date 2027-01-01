/* A STRUCT THAT HOLDS INSTANCES DROPS EACH MEMBER WHERE ITS SCOPE ENDS (1.6.137): a member dropped by hand would be
   dropped twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../run/autodrop.pl"
typedef struct two { track<int> t; int n; } two;
int main(void) { two s; s.t = tracked<int>("s.t", 1); track_int_drop(&s.t); return s.n; }
