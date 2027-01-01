/* refused: an unordered set of a struct of the program that holds a vector, which has no hash and no `==' (1.6.145) */
#include <unordered_set.pl>
#include <vector.pl>
typedef struct bag { vector<int> v; int n; } bag;
int main(void) {
    unordered_set<bag> s;
    return (int)len(s);
}
