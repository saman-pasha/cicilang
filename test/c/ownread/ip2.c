#define COMMON(t) extern t
typedef struct { int n; } box;
#include "ip2.h"
int main(void) { box b = { 4 }; return bget(&b) - 4; }
