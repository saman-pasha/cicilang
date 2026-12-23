/* A static object's initializer that clang takes with a warning (1.6.196, ir_ginit_ptrs/2) */
const int cx = 1;
int *px = &cx;
unsigned char *uc = "u";
struct s { char *p; const char *q; unsigned *u; } v = { "a", "b", (void *) 0 };
int n;
unsigned *un[2] = { 0, &n };
int main(void) { return *px - 1; }
