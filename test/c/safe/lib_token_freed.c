/* STRTOK OF A NULL ANSWERS A PLACE IN THE STRING THAT AN EARLIER CALL TOOK (1.6.83), never memory to free */
#include <stdlib.h>
#include <string.h>
int main(void) { char s[] = "a,b"; strtok(s, ","); char *t = strtok(0, ","); free(t); return 0; }
