/* A STEP OVER AN INSTANCE IS ITS TYPE MACRO'S _inc (1.6.130): a vector has none, and is refused by the function's name;
   in C++ the operator is C++'s own, which a struct has not */
#include <vector.pl>
int main(void) {
    vector<int> v;
    push_back(v, 1);
    ++v;
    return 0;
}
