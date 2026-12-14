/* <variant.pl>: a variant's alternative holds no pointer or owns what it points to, as an optional's value (0.308;
   CCLLIB.md's decision 2, 1.6.142) */
#include <variant.pl>
int main(void) {
    variant<int, char *> v;
    return (int)index(v);
}
