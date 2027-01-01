void g() {}
int main() {
  void *v = 0; void (*f)() = g;
  f = v;
  return 0;
}
