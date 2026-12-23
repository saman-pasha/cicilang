#include "tagspec1.h"
volatile struct S1 { int a; }; static volatile struct T1;
const struct T2 { int a; };
volatile enum E3 { e3 };
const volatile struct U4 { int a; };
_Atomic struct V5 { int a; };
inline struct S6 { int a; };
restrict struct S7 { int a; };
typedef static struct S8 { int a; };
inline static struct S9;
const restrict struct S10;
typedef inline struct S11;
static struct S12 { int a; };
int main(void) { return 0; }
