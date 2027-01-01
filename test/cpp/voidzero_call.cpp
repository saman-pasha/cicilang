int f(int *p) { return p ? 1 : 0; }
int main() {
  return f((void *)0);
}
