#include <stdio.h>
/* another unit's thread objects: each a thread's own, named by the thread's model */
extern _Thread_local int t; extern _Thread_local int ta[3]; extern _Thread_local struct P { int x, y; } tp; int bump(void); int *where(void);
int main(void) { t++; ta[1] = 7; tp.y = 5; printf("%d %d %d %d %d\n", t, bump(), ta[1], tp.x + tp.y, where() == &t); }
