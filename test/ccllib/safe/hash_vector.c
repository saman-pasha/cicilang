/* <functional.pl>: hash(x) over an instance is the instance's own hash (1.6.130), and a vector has none, as C++'s has
   none: refused by the name of the function that its type macro does not define */
#include <vector.pl>
#include <functional.pl>
int main(void) {
    vector<int> v;
    push_back(v, 1);
    return (int)hash(v);
}
