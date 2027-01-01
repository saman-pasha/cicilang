#include <unistd.h>
#define ARR_LEN(a) (sizeof(a) / sizeof(a[0]))
#define SZ(a) sizeof(a)
int f(int s[], char *p) { read(1, 3, 1); write(1, 'x', 1); 
 int k = ARR_LEN(s);
 k += SZ(s);
 return k + ARR_LEN(p) + sizeof(s); }
