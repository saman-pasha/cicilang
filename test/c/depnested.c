/* a deprecated function of a library header that another library header includes: its note in the inner header (1.6.173) */
#include <lk_depouter.h>
int main(void) { return oldfn(1) + outer_fn(2); }
