/* a library function declared again at file scope with other types: the first held to the builtin, the later ones to it (1.6.214) */
int malloc(int);
int malloc(long);
void *malloc(unsigned long);
int free(int);
void free(void *);
void free(long);
static int strlen(int);
static int strlen(long);
int foo(int);
int foo(long);
int main(void) { return 0; }
static int strlen(int x) { return x; }
