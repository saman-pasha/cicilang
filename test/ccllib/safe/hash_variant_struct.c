/* <variant.pl>: a variant's hash is its alternative's (1.6.130), and an alternative that is a struct has none: refused
   by the alternative's name */
#include <variant.pl>
#include <functional.pl>
typedef struct point { int x, y; } point;
int main(void) {
    variant<int, point> v = 3;
    return (int)hash(v);
}
