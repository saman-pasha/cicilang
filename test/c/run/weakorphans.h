/* weakorphans.h -- GCC's weak pragma in the program's own header, read raw (1.6.96) */
#pragma weak absent_fn
int absent_fn(void);
#pragma weak absent_obj
extern int absent_obj;
