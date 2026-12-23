#ifndef HDRWORD1_H
#define HDRWORD1_H
#define HQ "\q"
#define HK(x) x
static const char *o1 = HQ; /* a /* b */
static const int o2 = HK('ab');
#if 0
static int o3 = 'cd'; /* c /* d */
#else
static unsigned long o4 = 9999999999999999999;
#endif
#include "hdrword2.h"
static double o5 = 1e-400;
static const char *o7 = "??)";
#if 'zz'
#endif
#endif
