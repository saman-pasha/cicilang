int x = 1;
double g() {
  int *p = &x;
  return p;
}
int main() { return (int)g(); }
