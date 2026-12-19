/* the preprocessor's words under -E: #warning in the file and in headers, with their include chains, a pragma message in a
   header, a macro defined again, a predefined macro defined again and a builtin macro undefined (1.6.184); glibc's <stdint.h>,
   which defines __INT64_C again, says nothing, a library's header */
#include <stdint.h>
#warning top
#include "ewords/ew1.h"
#include "ewords/en1.h"
#pragma message "pm"
#define X 1
#define X 2
#define __x86_64__ 2
#define Y 1
#define Y 1
#undef __FILE__
#undef __STDC__
#define __LINE__ 3
#undef NOPE
int q;
