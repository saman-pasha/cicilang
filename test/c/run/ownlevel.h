/* ownlevel.h -- the program's own header, read in a run of its own (1.6.97): its __INCLUDE_LEVEL__ counts from its includer */
static const int lvl1 = __INCLUDE_LEVEL__;
static const char *const base1 = __BASE_FILE__;
#include "ownlevel2.h"
