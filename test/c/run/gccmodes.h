/* gccmodes.h (1.6.103): GCC's mode in the program's own header, which a conditional makes the preprocessor's read */
#ifndef GCCMODES_H
#define GCCMODES_H
#if defined(__STDC__) && __STDC__ > 0
typedef int hi8 __attribute__((mode(QI)));
typedef unsigned hu16 __attribute__((__mode__(__HI__)));
typedef int hword __attribute__((__mode__(__word__)));
#endif
#endif
