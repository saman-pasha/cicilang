/* refused (1.6.141): a vector's element that owns, copied by value out of the place that vv[0] gives -- the copy and
   the vector would free one block twice; at(vv, 0) moves it out */
#include <stdio.h>
#include <vector.pl>
int main(void) {
    vector<vector<int>> vv;
    vector<int> a;
    push(a, 1);
    push(vv, a);
    vector<int> x = vv[0];
    printf("%zu\n", len(x));
    return 0;
}
