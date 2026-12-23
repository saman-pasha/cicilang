#include "ma3.h"
#define F(a, b) a
int a = F(
#ifdef X
1
#else
2
#endif
);
int b = F(1
#error stopped here
, 2);
int c = F(
#pragma once
undeclared_one
#include <stdio.h>
, 2);
int d = F(
#embed "ma3.h"
#import "ma3.h"
#include_next "ma3.h"
#ident "x"
3, 4);
#define G(x) x
int e = G(1
#endif
);
int f = G(
#warning in the arguments
 3);
