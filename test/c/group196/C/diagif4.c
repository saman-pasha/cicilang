int f(int x) __attribute__((diagnose_if(x > 1, "w1", "warning"), diagnose_if(x > 2, "e1", "error"), diagnose_if(x > 2, "e2", "error"), diagnose_if(x > 0, "w2", "warning")));
int main(void) { f(1);
  f(2);
  f(3);
  return 0; }
