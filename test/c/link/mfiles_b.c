/* TWO MACRO FILES THAT DEFINE ONE PREDICATE, IN ONE BUILD (1.6.130): this unit is over the fixtures' tvector.pl, and
   mfiles_a.c over ccllib's <vector.pl>. Through 1.6.129 `cicilang mfiles_a.c mfiles_b.c' refused this file, `call to
   undeclared function 'vector_long_push'', and the other order built */
#include <stdio.h>
#include <stdlib.h>
#include "../run/tvector.pl"
int a_sum(void);
int c_sum(void);
/* a vector of long: the other units make vector<int> of ccllib's, and an instance's functions are linkonce by their
   names, so two units that made one name from two files would link with one of the two bodies (Not done) */
static int b_sum(void) {
    vector<long> v = { 0, 0, NULL };
    push(v, 10);
    push(v, 20);
    return (int)(at(v, 0) + at(v, 1)) + (int)len(v);
}
int main(void) { printf("%d %d %d\n", a_sum(), b_sum(), c_sum()); return 0; }
