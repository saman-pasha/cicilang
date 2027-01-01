/* Headers of a library path, read by their tables: a cap that one leaves is its includer's, once where a guard holds the
   header, and a guarded header gives its macros once (the reader gate's k184c, under COCOLOG_LIBRARY's test/c/syslib) */
#include <lk_lp.h>
struct mine { char c; int i; };
#include <lk_lpop.h>
struct natural { char c; int i; };
#include <lk_lg.h>
#include <lk_lg.h>
#include <lk_lpop.h>
struct after { char c; int i; };
#include <lk_l1.h>
#include <lk_l2.h>
#include <lk_l1.h>
int vals[] = { sizeof(struct lk_in), sizeof(struct mine), sizeof(struct natural), sizeof(struct lk_lg), sizeof(struct after), LK_VAL };
#define LK_VAL 3
