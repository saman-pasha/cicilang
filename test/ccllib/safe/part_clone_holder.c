/* refused: a copy of an optional of a struct that holds instances, which has no clone (1.6.145) */
#include <optional.pl>
#include <vector.pl>
typedef struct bag { vector<int> v; int n; } bag;
int main(void) {
    optional<bag> a;
    optional<bag> b = clone(a);
    return has_value(b);
}
