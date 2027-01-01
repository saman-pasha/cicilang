/* OPERATORS ON INSTANCES (0.266): the reader check k140 -- << of a pointer to an int calls tbuf_char_shl_ptr_int, which the
   macro does not define (a float goes to tbuf_char_shl_double since 1.6.214) */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include "run/topers.pl"
int main(void) {
    tbuf<char> out = { 0 };
    out << (int *)0;
    return 0;
}
