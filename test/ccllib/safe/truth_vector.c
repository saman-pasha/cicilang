/* THE TRUTH VALUE OF AN INSTANCE IS ITS TYPE MACRO'S _bool (1.6.130): a vector has none, as C++'s has no conversion to
   bool, and is refused as a struct is where a condition stands */
#include <vector.pl>
int main(void) {
    vector<int> v;
    push_back(v, 1);
    if (v) return 1;
    return 0;
}
