/* deps.c -- the files of a run for -M and its kin (1.6.183): a header by the includer's directory, by -I, by -iquote, by <...>,
   by a macro's name and by a path through `..', one of `#pragma once' by two spellings, one twice, and __has_include's */
#include "inc/a.h"
#include "b.h"
#include "c.h"
#include "sub/d.h"
#include "a.h"
#include <a.h>
#define HDR "e.h"
#include HDR
#if __has_include("nothere.h") || __has_include("f.h")
#endif
int main(void) { return A + B + C + D + E - 15; }
