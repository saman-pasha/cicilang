/* refused: the text of a string that ends with its full expression, kept after it (1.6.214) */
#include <stdio.h>
#include <string.pl>
int main(void) { string a = "xy"; const char *p = c_str(a + "z"); printf("%s\n", p); return 0; }
