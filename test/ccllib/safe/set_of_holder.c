/* refused: a set of a struct of the program that holds a vector, which has no `<' and no hash (1.6.144, 1.6.145) */
#include <set.pl>
#include <vector.pl>
typedef struct bag { vector<int> v; } bag;
int main(void) {
    set<bag> s;
    return (int)len(s);
}
