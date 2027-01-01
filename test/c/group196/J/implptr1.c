int main(void) {
  char *p = undeclared_fn(2);
  char c = 300;
  return c + (p != 0);
}
