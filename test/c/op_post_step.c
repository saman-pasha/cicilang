/* OPERATORS ON INSTANCES, PART 3 (1.6.130): the reader check k174 -- q-- is _post_dec, which plain<> has not */
#include "run/topers3.pl"
int main(void) {
    plain<> q = { 1 };
    q--;
    return q.v;
}
