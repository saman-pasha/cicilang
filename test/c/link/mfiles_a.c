/* TWO MACRO FILES THAT DEFINE ONE PREDICATE, IN ONE BUILD (1.6.130): this unit is over ccllib's <vector.pl>, whose
   type_vector/3 makes ccllib's vector; mfiles_b.c is over the fixtures' tvector.pl, whose type_vector/3 makes another.
   The two are built by one command, one process, in both orders, and each unit meets the clauses of its own file */
#include <stdio.h>
#include <vector.pl>
int a_sum(void) {
    vector<int> v;
    push_back(v, 3);
    push_back(v, 4);
    int s = 0;
    for (size_t i = 0; i < size(v); i++) s += v[i];
    return s;
}
