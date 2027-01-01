#include <stdint.h>
typedef unsigned short c16;
char ok1[2][4] = {{"abc"}, {"d"}}; struct { struct { uint8_t a[3]; } in; c16 w[4]; } deep = { { {"ab"} }, {u"abc"} };
void f(void) { static uint8_t s[][4] = {{"abc"}, {"def"}}; static struct { uint8_t t[4]; } r = {{"ab"}}; (void)s; (void)r; }
