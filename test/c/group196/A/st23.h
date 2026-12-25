#define H <limits.h>
#include H
#ifndef UCHAR_MAX
#error "no"
#endif
#if UCHAR_MAX != 255
#error "255"
#endif
static int um = UCHAR_MAX;
