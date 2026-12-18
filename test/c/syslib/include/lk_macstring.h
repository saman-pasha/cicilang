/* Apple's <string.h>, <strings.h> and <secure/_string.h>, their form (1.6.170): no mempcpy; the copies, the fills and the
   catenations are macros over the _chk builtins, each over two lines, the object size of type 0 for memory and 1 for strings */
#ifndef LK_MACSTRING_H
#define LK_MACSTRING_H
typedef __SIZE_TYPE__ size_t;
void *memcpy(void *, const void *, size_t);
void *memmove(void *, const void *, size_t);
void *memset(void *, int, size_t);
int memcmp(const void *, const void *, size_t);
char *strcpy(char *, const char *);
char *stpcpy(char *, const char *);
char *strncpy(char *, const char *, size_t);
char *stpncpy(char *, const char *, size_t);
char *strcat(char *, const char *);
char *strncat(char *, const char *, size_t);
int strncmp(const char *, const char *, size_t);
int strncasecmp(const char *, const char *, size_t);
char *strndup(const char *, size_t);
size_t strlen(const char *);
int bcmp(const void *, const void *, size_t);
void bzero(void *, size_t);
#define __lk_mobsz0(object) __builtin_object_size (object, 0)
#define __lk_mobsz(object) __builtin_object_size (object, 1)
#undef memcpy
#define memcpy(dest, ...) \
		__builtin___memcpy_chk (dest, __VA_ARGS__, __lk_mobsz0 (dest))
#undef memmove
#define memmove(dest, ...) \
		__builtin___memmove_chk (dest, __VA_ARGS__, __lk_mobsz0 (dest))
#undef memset
#define memset(dest, ...) \
		__builtin___memset_chk (dest, __VA_ARGS__, __lk_mobsz0 (dest))
#undef strcpy
#define strcpy(dest, ...) \
		__builtin___strcpy_chk (dest, __VA_ARGS__, __lk_mobsz (dest))
#undef stpcpy
#define stpcpy(dest, ...) \
		__builtin___stpcpy_chk (dest, __VA_ARGS__, __lk_mobsz (dest))
#undef stpncpy
#define stpncpy(dest, ...) \
		__builtin___stpncpy_chk (dest, __VA_ARGS__, __lk_mobsz (dest))
#undef strncpy
#define strncpy(dest, ...) \
		__builtin___strncpy_chk (dest, __VA_ARGS__, __lk_mobsz (dest))
#undef strcat
#define strcat(dest, ...) \
		__builtin___strcat_chk (dest, __VA_ARGS__, __lk_mobsz (dest))
#undef strncat
#define strncat(dest, ...) \
		__builtin___strncat_chk (dest, __VA_ARGS__, __lk_mobsz (dest))
#undef bzero
#define bzero(dest, ...) \
		__builtin___memset_chk (dest, 0, __VA_ARGS__, __lk_mobsz0 (dest))
#endif
