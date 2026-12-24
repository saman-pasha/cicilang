/* LIST AND MAP LITERALS (0.263): the driver check -- a literal where no place gives it a type, a cast to void's operand, is refused
   by name (a branch of a conditional has its place's type since 1.6.214) */
#include <stdlib.h>
#include "run/tvector.pl"
#include "run/literal.pl"
int main(int argc, char **argv) {
    (void)argv;
    vector<int> a = argc > 1 ? [1] : [2]; (void)[3];
    return (int)len(a);
}
