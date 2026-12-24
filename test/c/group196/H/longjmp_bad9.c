/* the function's own buffer, which no setjmp of the path set */
#include <setjmp.h>
int main(int argc, char **argv) { jmp_buf e; if (argc > 1) { if (setjmp(e)) return 0; } (void)argv; longjmp(e, 1); }
