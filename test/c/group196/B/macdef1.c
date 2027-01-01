#define FN(name) int name(void) { }
#define END }
#define ID(x) x
FN(a)
FN(b)
int c(void) { END
ID(int d(void) { })
int e(void) { ID(}) 
