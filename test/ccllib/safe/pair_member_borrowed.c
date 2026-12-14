/* refused: a member that owns, given a value read out of a place that a borrow reaches -- the pair's drop drops it, and
   the place's object frees it still (1.6.142) */
#include <pair.pl>
#include <string.pl>
int main(void) {
    string a = "alpha-of-the-long-name";
    string *pa = &a;
    pair<string, int> p = {*pa, 1};
    return p.second;
}
