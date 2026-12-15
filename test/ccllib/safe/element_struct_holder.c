/* refused: an element that owns is an instance's object or an own pointer -- a struct of the program that holds instances
   has a drop whose name no C text writes, and no clone (1.6.143) */
#include <vector.pl>
typedef struct bag { vector<int> items; int n; } bag;
int main(void) {
    vector<bag> v;
    bag b;
    b.n = 1;
    push(v, b);
    vector<bag> w = clone(v);
    return (int)len(w);
}
