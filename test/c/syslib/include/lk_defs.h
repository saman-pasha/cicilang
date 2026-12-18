/* A library header's macros that a file defines again or names in a value (1.6.167): each one's place is kept in the header's
   table, so that the file's #define of the name with another body is clang's `macro redefined' with its note at this
   header's line, and a conversion's word of a value that the macro writes has clang's note `expanded from macro' here */
#ifndef LK_DEFS_H
#define LK_DEFS_H
#define LK_LIMIT 4096
#define LK_NAME "lk"
#define LK_MAX(a, b) ((a) > (b) ? (a) : (b))
#define LK_EMPTY
#define LK_SAME (1 + 2)
#define LK_ALIAS LK_LIMIT
#define LK_GONE 7
#define LK_WIDE 70000
/* ... and what a library header's macro writes: clang says its word where the program's file uses the macro */
#define LK_TINY 1e-400
#define LK_ESC "\q"
#define LK_BIG 9223372036854775808
#define LK_NOT(a, b) (!a == b)
#define LK_DIV(p) (sizeof(p) / sizeof(*p))
#define LK_TWICE const const int
#define LK_ELSE(a, b) if (a) if (b) x = 1; else x = 2
#define LK_MC 'ab'
#define LK_PK __attribute__((packed))
#define LK_LOG(s) (s)
#define LK_ZERO 0.0
#define A_LK_LIMIT 9   /* a name that ends in another's: a place is asked by the whole name */
int lk_defs_fn(int);
#endif
