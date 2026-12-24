/* the declarations that are no redefinition of a builtin (1.6.196) */
int fread; static int malloc = 3; typedef int realloc; struct s { int calloc; }; enum e { exp, sin };
int f(int abs) { int free = 2; return abs + free + malloc; }
int main(void) { return f(1) - 6; }
