/* OPERATORS ON INSTANCES, PART 2 (0.284): the reader check k153 -- q[1] is a value, and peek<K> defines no _set_item,
   so |= has nothing to write the element with (a macro that defines one takes it since 1.6.132) */
#include <stddef.h>
#include "run/topers2.pl"
int main(void) {
    peek<8> q = { 0 };
    q[1] |= 1;
    return 0;
}
