/* A typedef of an enum of no tag in a library header, as Apple's <sys/wait.h> has `idtype_t' for <stdlib.h> (1.6.168) */
#ifndef LK_ENUM_H
#define LK_ENUM_H
typedef enum {
 LK_P,
 LK_Q,
 LK_R
} lk_idtype_t;
int lk_enum_fn(lk_idtype_t);
#endif
