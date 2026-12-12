/* TWO MACRO FILES OF ONE UNIT THAT DEFINE ONE PREDICATE (1.6.130): the reader check k178 -- ccllib's <vector.pl> and the
   fixtures' tvector.pl both define type_vector/3, and a unit has one of them */
#include <stdlib.h>
#include <vector.pl>
#include "run/tvector.pl"
int main(void) { vector<int> v = { 0, 0, NULL }; return (int)len(v); }
