/* the first header: no pragma of its own, so its structs take the cap at its #include, and so do the structs of the
   header that it includes (1.6.104) */
struct ph_one { char c; int i; };
#include "packheaders2.h"
