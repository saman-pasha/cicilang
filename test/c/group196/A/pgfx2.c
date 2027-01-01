#include <stdio.h>
#pragma redefine_extname old puts
int old(const char *);
int old2(const char *);
#pragma redefine_extname old2 puts
#pragma redefine_extname st st_other
static int st(void) { static int old = 3; return old; }
#pragma redefine_extname v v_other
int v = 4; extern int v_other;
int main(void) { old("a"); old2("b"); { extern int old(const char *); old("c"); } printf("%d %d\n", st(), v_other); return 0; }
