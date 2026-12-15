/* refused: a copy of a vector of structs that hold instances -- such a struct is an element since 1.6.145, dropped by
   its drop's C name, and it has no clone (1.6.143 refused it as an element) */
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
