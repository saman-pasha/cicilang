/* AN OWN HEADER'S MACRO STANDS AFTER A LIBRARY HEADER THAT DEFINES IT UNDER #ifndef N ALONE (1.6.163): the library's MIN, MAX
   and SPAN are skipped, as Apple's <sys/param.h> skips its MIN; its AVG, its WIDTH defined again out of such a group and its
   CLAMP, which the own header undefined, are the library's; built with -isystem sysguard, as C and as C++ */
#include <stdio.h>
#include "ownguard_h.h"
#include <ownguard_lib.h>
int main(void) {
#ifdef CLAMP
    printf("CLAMP %d\n", CLAMP);
#endif
    printf("%d %d %d %d %d\n", MIN(3, 4), MAX(3, 4), AVG, SPAN, WIDTH);
    return 0;
}
