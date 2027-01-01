int main() {
  typedef int *IP;
  { typedef double *IP; IP p = 3; return p ? 0 : 1; }
}
