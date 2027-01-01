void done(int *p) { (void)p; }
int main(void) {
  void *t = &&out;
  {
    int v __attribute__((cleanup(done))) = 1;
    goto *t;
  }
out:
  return 0;
}
