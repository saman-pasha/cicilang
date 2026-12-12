/* TWO MACRO FILES THAT DEFINE ONE PREDICATE, IN ONE PROCESS (1.6.130): the reader check k178 reads this file, over the
   fixtures' tvector.pl, after mfiles_two.c loaded ccllib's <vector.pl>: tvector.pl is read again, and the vector is its */
#include <stdlib.h>
#include "run/tvector.pl"
int main(void) { vector<int> v = { 0, 0, NULL }; push(v, 5); return at(v, 0) + (int)len(v); }
