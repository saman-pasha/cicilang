// ... twice under two sets of them, and one that names a macro in its text alone (1.6.196)
#define NO_Y 1
#include <mi_cfg.h>
#define TMPL_T int
#define TMPL_NAME add_int
#include <tmpl.h>
#undef TMPL_T
#undef TMPL_NAME
#define TMPL_T double
#define TMPL_NAME add_dbl
#include <tmpl.h>
int main(void) { _Static_assert(sizeof(add_int(3, 4)) == 4 && sizeof(add_dbl(1.5, 2)) == 8, ""); return v; }
