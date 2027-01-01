typedef volatile struct {
  int a;
} VS;
int main(void) { VS v = {2}; int *p = &v; return 0; }
