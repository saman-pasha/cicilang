int *g() {
  typedef double D;
  D d = 1.5;
  return d;
}
int main() { return g() ? 0 : 1; }
