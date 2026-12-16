typedef const struct { int a; } CP;
typedef struct { int b; } NP;
int main(void) { CP c = {1}; NP n = {2}; c.a = 3; int *p = &n; return 0; }
