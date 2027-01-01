/* a static object's constant is held to its place's type (C17 6.7.9\/11) */
int f(void) { static double *q = 3; return q != 0; }
int main(void) { return 0; }
