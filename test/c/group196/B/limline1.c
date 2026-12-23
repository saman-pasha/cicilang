#include <limits.h>
char c = INT_MAX;
int main(void) { char d = INT_MIN; return c + d; }
#include <stdbool.h>
signed char u = UCHAR_MAX, w = USHRT_MAX;
