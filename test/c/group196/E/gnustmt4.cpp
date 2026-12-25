// a statement expression's own local under the place of an assignment (1.6.219)
int main() { int x = 1; *({ int *q = &x; q; }) = 3; return x; }
