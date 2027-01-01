/* A LIBRARY HEADER'S TYPEDEF OF AN ENUM OF NO TAG, READ AGAIN (1.6.168): the file includes the library header, a macro file
   and its own header, which includes the library header too and is read with its macros expanded, the library's text in
   it, under the unit's tables. The enum's second read failed the item, the header's read stopped there with no word, and
   `lsum(&lv)' was the instance's function by name -- the fixture tvector.c over Apple's <stdlib.h>, on a Mac alone */
#include <stdlib.h>
#include <lk_enum.h>
#include "run/tvector.pl"
#include "enumagain.h"
int main(void) {
    vector<long> lv = { 0, 0, NULL };
    push(lv, 30L);
    push(lv, 12L);
    lk_idtype_t k = LK_Q;
    return (int)lsum(&lv) + hcount + (int)k - 46;
}
