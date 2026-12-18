/* A library header's macros that write an attribute (1.6.167): clang says its word of an attribute that it does not know
   where the program's file uses the macro, with the note `expanded from macro' at this header's line */
#ifndef LK_ATTRS_H
#define LK_ATTRS_H
#define LK_ATTR __attribute__((unsed))
#define LK_WRAP(x) __attribute__((x))
#define LK_ANAME unsed
#define LK_BR [[noretrun]]
#define LK_KNOWN __attribute__((unused))
#endif
