// a switch over a string literal, by its array (1.6.214)
int f(int *p) {
  switch ("a") { case 1: break; }
  switch (L"ab") { default: break; }
  switch (p) { case 1: break; }
  switch ("ab"[0]) { case 1: break; }
  return 0;
}
int main(void) { return 0; }
