#define HP 2
#pragma pack(push, h, HP)
#include <time.h>
struct H1 { char c; int x; };
#pragma pack(push, 1)
struct H2 { char c; int x; };
#pragma pack(pop, h)
struct H3 { char c; int x; };
#pragma pack(push, 3)
#pragma pack(8) y
