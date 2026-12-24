/* sizeof's operand is not evaluated, and makes no temporary: an array member of a call's value keeps its type */
#include <stdio.h>
#include <string.pl>
int main(void) { printf("%d %d %d\n", (int)sizeof(to_string(5).u.small), (int)sizeof(to_string(5)) == (int)sizeof(string), (int)to_string(12).len); return 0; }
