int main() { int x = 1; int *p = &x; const int **q; q = &p; return **q - 1; }
