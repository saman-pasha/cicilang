/* <optional.pl>: a relation with a value takes a number that converts to the optional's own type since 1.6.214, `d == 2' over
   an optional<double>; a text is none, as C++ finds no relation of the two (0.300) */
#include <optional.pl>
int main(void) {
    optional<double> d = 2.0;
    return d == "2";
}
