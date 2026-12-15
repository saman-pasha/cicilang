/* a set of a struct of the program that holds a vector */
#include <set.pl>
#include <vector.pl>
typedef struct bag { vector<int> v; } bag;
int main(void) {
    set<bag> s;
    return (int)len(s);
}
