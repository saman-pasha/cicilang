int main(void) {
  void *p = &&nowhere;
  return p != 0;
}
