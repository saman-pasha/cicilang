/* a library header, by -isystem, whose definitions stand under #ifndef N, #if !defined(N) and #if !defined N, beside one
   that does not and one that a later group defines again out of such a group (ownguard.c) */
#ifndef _OWNGUARD_LIB_H
#define _OWNGUARD_LIB_H
#ifndef MIN
#define MIN(a, b) (((a) < (b)) ? (a) : (b))
#endif
#if !defined(MAX)
#define MAX(a, b) 7
#endif
#define AVG 5
#ifndef CLAMP
#define CLAMP 3
#endif
#if !defined SPAN
#define SPAN 11
#endif
#ifndef WIDTH
#define WIDTH 20
#endif
#undef WIDTH
#define WIDTH 21
#endif
