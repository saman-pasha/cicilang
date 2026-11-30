/* GETPWUID ANSWERS THE LIBRARY'S OWN RECORD (1.6.83), which the program never frees */
#include <pwd.h>
#include <stdlib.h>
int main(void) { struct passwd *pw = getpwuid(0); free(pw); return 0; }
