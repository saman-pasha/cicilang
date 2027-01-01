/* refused: an any's value that owns is an instance's object, whose clone the any calls -- a struct of the program that
   holds instances has none (1.6.143) */
#include <any.pl>
#include <vector.pl>
typedef struct bag { vector<int> items; int n; } bag;
int main(void) {
    bag b;
    b.n = 1;
    any<> a = b;
    return has_value(a);
}
