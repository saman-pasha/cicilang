#define NOPE "nothere.h"
#include NOPE
#undef NOPE
#define NOPE "im1.h"
#include "other.h"
int main(void) { return 0; }
