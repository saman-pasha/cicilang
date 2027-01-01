/* OPERATORS ON INSTANCES (0.266): the reader check k140 -- a step writes its operand, and a call's value is no lvalue
   (`(a + b) == c', which was refused here, takes the sum in a temporary since 1.6.214, as C++ does) */
#include "run/topers3.pl"
tally<int> make(void);
int main(void) {
    ++make();
    return 0;
}
