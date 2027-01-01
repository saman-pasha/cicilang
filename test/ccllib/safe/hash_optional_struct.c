/* <optional.pl>: an optional's hash is its value's (1.6.130), and a struct has none: refused by name */
#include <optional.pl>
#include <functional.pl>
typedef struct point { int x, y; } point;
int main(void) {
    point p = { 1, 2 };
    optional<point> o = p;
    return (int)hash(o);
}
