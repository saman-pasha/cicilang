// the bytes of an #embed in a header, a weak alias and a cap that a header leaves
#include <stdio.h>
#include "st13.h"
struct mine { char c; int i; };
#include "st13b.h"
struct nat { char c; int i; };
int target(void) { return 7; }
int named(void);
int main(void) { printf("%d %d %d %d %d %d\n", (int) sizeof e, e[0], (int) sizeof(struct mine), (int) sizeof(struct nat), (int) sizeof(struct hs), named()); return 0; }
