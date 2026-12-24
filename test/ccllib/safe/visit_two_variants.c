/* <variant.pl>: visit<f> of two variants (1.6.214) calls the function of the two alternatives' words, and a family that has not
   each is refused, as C++ refuses a visitor that does not take each (0.308 refused the second variant) */
#include <variant.pl>
static int show_int(int x) { return x; }
static int show_double(double x) { return (int)x; }
int main(void) {
    variant<int, double> v = 1, w = 2.5;
    return visit<show>(v, w);
}
