/* <span.pl>: a span of a fixed extent (1.6.214) is made of an array of that count: `span<int, 4>' of an int[3] is refused, as
   C++ refuses it (0.295 refused the type) */
#include <span.pl>
int main(void) {
    int a[3] = {1, 2, 3};
    span<int, 4> s = a;
    return (int)len(s);
}
