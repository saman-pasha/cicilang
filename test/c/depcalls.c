void f(void) {
  __attribute__((deprecated)) void (*lp)(void) = 0;
  lp();
  __attribute__((deprecated)) int x = 1;
  (void)x;
}
void g(void) {
  __attribute__((deprecated)) int y = 1;
  (void)y;
  __attribute__((deprecated)) void (*lq)(void) = 0;
  lq();
}
void h(void) {
  __attribute__((deprecated)) void (*lr)(void) = 0;
  lr();
  lr();
}
int main(void) { return 0; }
