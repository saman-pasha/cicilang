/* the third header: a cap of its own around its #include of the fourth, popped before its own struct (1.6.104) */
#pragma pack(push, 1)
#include "packheaders4.h"
#pragma pack(pop)
struct ph_three { char c; int i; };
