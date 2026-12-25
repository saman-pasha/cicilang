/* a static function of a library function's name, declared before it is defined, is no library's (1.6.214) */
static int strlen(int);
static int strlen(int x) { return x; }
static double sin(int x) { return x; }
static void *malloc(int x) { return (void *)0; }
static int abs(long);
int f(void) { static int x; return strlen(3) + (int)sin(2) + (malloc(1) != 0); }
int main(void) { return 0; }
