#include "blocks11.h"
extern int printf(const char *, ...);
void *_NSConcreteStackBlock[32]; void *_NSConcreteGlobalBlock[32];
int main(void) { int k = 4; printf("%d\n", callit(^(int x) { return x * k; })); return 0; }
