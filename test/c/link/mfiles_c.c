/* TWO MACRO FILES THAT DEFINE ONE PREDICATE, IN ONE BUILD (1.6.130): a second unit over ccllib's <vector.pl>, read
   after mfiles_b.c took type_vector/3: the file is read again, and this unit meets ccllib's vector */
#include <vector.pl>
int c_sum(void) {
    vector<int> v;
    push(v, 3);
    push(v, 40);
    return v[0] + v[1] + (int)len(v);
}
