#define C '\777'
int c = C;
#undef C
#define C 1
int d = C;
int main(void) { return 0; }
