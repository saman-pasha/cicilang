int use(char *);
int main(void) {
  char *p; p = undeclared_fn(2);
  use(undeclared_fn(3));
  int n = undeclared_fn(4);
  char c = 300;
  return c + n;
}
