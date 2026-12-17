/* An #include in each arm of a conditional, the form of Apple's <machine/_types.h> (1.6.166): read raw, both headers were read */
#ifndef _LK_MACHINE_H_
#define _LK_MACHINE_H_
#if defined (__i386__) || defined(__x86_64__)
#include "lk_i386/lk_arch.h"
#elif defined (__arm__) || defined (__arm64__) || defined(__aarch64__)
#include "lk_arm/lk_arch.h"
#else
#error architecture not supported
#endif
#endif
