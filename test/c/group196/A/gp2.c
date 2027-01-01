struct s { char *p; int *q; };
double d;
struct s v = { 0, &d };
int main(void) { return 0; }
