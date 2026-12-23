int before __attribute__((bogus1));
signed char w1 = 300;
#include "ht1.h"
signed char w2 = 301;
int after __attribute__((bogus2));
#include "ht2.h"
int main(void) { return 0; }
