/* A LIBRARY HEADER THAT ASKS THE NAME WHICH THE ONE BEFORE IT DEFINES (1.6.196, pp_ftm_asked/2): clang's sizes are 8 and 1 -- the
   second name is one that no header defines */
#include <lk_want.h>
#include <lk_ask1.h>
int lk_sizes[] = { sizeof(lk_ask1_t), 1 };
int main(void) { return 0; }
