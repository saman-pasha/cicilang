/* AN OWN HEADER THAT <...> FINDS THROUGH -I, ITS NAME A HEADER'S OF THE INCLUDER'S DIRECTORY TOO (1.6.182): the file of -I's directory,
   read as the program's by its whole path, never the includer's directory's */
#include <stdio.h>
#define AO_WANT 4
#include <aocfg.h>
int main(void) { printf("%d %d\n", ao_wanted, AO_FROM); return 0; }
