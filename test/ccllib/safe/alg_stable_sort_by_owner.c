/* refused: stable_sort_by over a vector of strings -- it reads each element by value or stores one value in many places, and a
   string read by value moves out of the vector (1.6.145) */
#include <vector.pl>
#include <algorithm.pl>
#include <string.pl>
int main(void) {
    vector<string> v, u;
    string w0 = "alpha-of-the-long-name", w1 = "beta-of-the-long-name";
    string w2 = clone(w0);
    push(v, w2);
    push(u, clone(w1));
    size_t k = 0;
    stable_sort_by(v, x, y, len(x) < len(y));
    return (int)k + (int)len(w0) + (int)len(w1);
}
