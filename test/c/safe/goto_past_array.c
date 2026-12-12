/* a goto past an own array's declaration (1.6.131): its elements would be garbage that must be freed, as the fall-through's are (0.138) */
#include <stdlib.h>
int main(void) { int n = 0; goto in; { own char *a[2] = { 0, 0 }; in: n++; } return n; }
