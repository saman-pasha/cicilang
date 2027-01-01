#include <stdio.h>
char b[7]; struct S { char a[4]; char z[8]; } s;
int main(void) { char *q = b; int i = 2;
 printf("%zd %zd %zd %zd\n", (ssize_t)__builtin_object_size(b - 1, 0), (ssize_t)__builtin_object_size(b + 7, 0), (ssize_t)__builtin_object_size(b + 9, 0), (ssize_t)__builtin_object_size(&b[-2], 1));
 printf("%zd %zd %zd\n", (ssize_t)__builtin_object_size(s.z + 9, 1), (ssize_t)__builtin_object_size(s.a - 1, 0), (ssize_t)__builtin_object_size(b + i, 0)); return 0; }
