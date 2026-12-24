struct { int c; } obj;
int main(void) { char *q = &obj; int x = obj; obj = 3; const struct { int a; } k = {1}; k.a = 2; union { int a; } u; float *f = &u; return 0; }
