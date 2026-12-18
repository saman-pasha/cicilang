/* GNU gettext's <libintl.h>, its form on a Mac (1.6.170): in C each function is a macro of its libintl_ name, which the
   declaration after it declares with format_arg; in C++ an inline function over it */
#ifndef LK_INTL_H
#define LK_INTL_H
#ifdef __cplusplus
extern "C" {
#endif
#ifdef __cplusplus
extern char *libintl_gettext (const char *__msgid) __attribute__ ((__format_arg__ (1)));
static inline __attribute__ ((__format_arg__ (1))) char *gettext (const char *__msgid) { return libintl_gettext (__msgid); }
#else
#define gettext libintl_gettext
extern char *gettext (const char *__msgid) __attribute__ ((__format_arg__ (1)));
#define dgettext libintl_dgettext
extern char *dgettext (const char *__domainname, const char *__msgid) __attribute__ ((__format_arg__ (2)));
#endif
#ifdef __cplusplus
}
#endif
#endif
