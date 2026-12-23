int f(int a, int (*g)(int a), int b[a]);
struct s { int (*p)(int a); int (*q)(int a, int); };
typedef void V; extern void ev; extern V ev2;
int main(void) { return 0; }
