/* TWO MACRO FILES THAT DEFINE ONE PREDICATE, IN ONE PROCESS (1.6.130): a program over ccllib's <vector.pl> whose name
   sorts before elemborrow.c, literal.c, tvector.c and unread.c, which are over the fixtures' tvector.pl. The compile
   gate builds its run fixtures in one process in their names' order; through 1.6.129 a fixture over <vector.pl> that
   came before those broke each of them -- its type_vector/3 answered their calls --, and no such fixture could stand
   here. cicilang++ builds this file too */
#include <stdio.h>
#include <vector.pl>
int main(void) {
    vector<int> v;
    for (int i = 1; i <= 5; i++) push_back(v, i * i);
    int s = 0;
    for (size_t i = 0; i < size(v); i++) s += v[i];
    printf("%zu %d %d %d\n", size(v), front(v), back(v), s);
    return 0;
}
