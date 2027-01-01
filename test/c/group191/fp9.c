double d;
int main(void) { int a[2] = {0, 0}; int *d = a; { char *c = (char *)d; int *q = d; return q[0] + (c != (char *)a); } }
