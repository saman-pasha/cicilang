// ... whose new memory is lost (1.6.214)
#include <stdbool.h>
#include <stdlib.h>
bool f(void) { int *p = malloc(4); return p; }
