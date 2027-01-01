int main() { int x = 1; const int *cp = &x; const int **a = &cp;
  int *const *b = a; return **b - 1; }
