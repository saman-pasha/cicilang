/* A GLOBAL STRUCT THAT HOLDS INSTANCES IS DROPPED AFTER main, EACH MEMBER (1.6.137): its member dropped by hand would be
   dropped twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../run/autodrop.pl"
typedef struct two { track<int> t; int n; } two;
two g;
int main(void) { g.t = tracked<int>("g.t", 1); track_int_drop(&g.t); return 0; }
