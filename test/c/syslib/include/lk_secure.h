/* A library header that defines the C library's functions as macros over clang's _chk builtins, the form of Apple's
   <secure/_string.h> and <secure/_stdio.h> (1.6.167): a warning of a call that such a macro's body writes is said at the
   file's line, with clang's note `expanded from macro' at the line of the #define that holds the token -- one line, and a
   body over several by a backslash */
#ifndef LK_SECURE_H
#define LK_SECURE_H
#ifdef __cplusplus
extern "C" {
#endif
typedef __SIZE_TYPE__ lk_sz;
char *strcpy(char *, const char *);
void *memcpy(void *, const void *, lk_sz);
void *memset(void *, int, lk_sz);
char *strncpy(char *, const char *, lk_sz);
char *strcat(char *, const char *);
int sprintf(char *, const char *, ...);
int snprintf(char *, lk_sz, const char *, ...);
#ifdef __cplusplus
}
#endif
#define __lk_obsz0(object) __builtin_object_size (object, 0)
#define __lk_obsz(object) __builtin_object_size (object, 1)
#undef strcpy
#define strcpy(dest, ...) \
		__builtin___strcpy_chk (dest, __VA_ARGS__, __lk_obsz (dest))
#undef memcpy
#define memcpy(dest, ...) \
		__builtin___memcpy_chk (dest, \
		  __VA_ARGS__, __lk_obsz0 (dest))
#undef memset
#define memset(dest, ...) __builtin___memset_chk (dest, __VA_ARGS__, __lk_obsz0 (dest))
#undef strncpy
#define strncpy(dest, ...) __builtin___strncpy_chk (dest, __VA_ARGS__, __lk_obsz (dest))
#undef strcat
#define strcat(dest, ...) __builtin___strcat_chk (dest, __VA_ARGS__, __lk_obsz (dest))
#undef sprintf
#define sprintf(str, ...) \
  __builtin___sprintf_chk (str, 0, __lk_obsz(str), \
                           __VA_ARGS__)
#undef snprintf
#define snprintf(str, len, ...) __builtin___snprintf_chk (str, len, 0, __lk_obsz(str), __VA_ARGS__)
#endif
