/* Apple's <sys/cdefs.h>, its form (1.6.170): an attribute by a macro */
#ifndef LK_MACCDEFS_H
#define LK_MACCDEFS_H
#define __lk_mdeprecated_msg(_msg) __attribute__((__deprecated__(_msg)))
#define __lk_mprintflike(fmtarg, firstvararg) \
		__attribute__((__format__ (__printf__, fmtarg, firstvararg)))
#endif
