/* the tree's lines are #line's (1.6.162, the owner's decision): ok at 3, bad at 40 and its return at 41, last at 10 */
#include "linetree_h.h"
int ok(void) { return hok(); }
#line 40 "orig.c"
int bad(void) {
  return 1;
}
#line 10
int last(void) { return 2; }
