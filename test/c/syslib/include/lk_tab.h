/* A declaration that names the macros of a header that this one includes, and none of its own (1.6.166) */
#ifndef LK_TAB_H
#define LK_TAB_H
#include <lk_n.h>
struct lk_tab { int cells[LK_N]; LK_T tag; };
typedef LK_T lk_tag_t;
#endif
