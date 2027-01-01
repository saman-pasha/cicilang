/* An error of a header between two words of the file, which stand before and after its #include (1.6.196, dr_scans_before/2) */
#include <stdlib.h>
int b1 __attribute__((bogus1));
#include "ht7.h"
int b2 __attribute__((bogus2));
int main(void) { return hu(); }
