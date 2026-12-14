/* refused: a literal's element that owns, read out of a place that a borrow reaches -- the element moves into the
   container, and the place's object frees it still (1.6.142) */
#include <vector.pl>
#include <string.pl>
int main(void) {
    string a = "alpha-of-the-long-name";
    string *pa = &a;
    vector<string> v = [*pa];
    return (int)len(v);
}
