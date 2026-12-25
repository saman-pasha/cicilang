void f(int p) { const int q = p; int r = 3;
  int *a = (int[r]){ 1 };
  int *b = (int[q]){ 1 };
  int *c = (int[p + 1]){ 1 };
  int *d = (int[r]){ };
}
int k; int *fp = (int[k]){ 1 };
int main(void) { return 0; }
