void g() {}
int main() {
  void *v = (void *)0;
  v = g;
  return v ? 0 : 1;
}
