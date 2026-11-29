int main() {
  void *v = 0;
  void (*f)() = v;
  return f ? 0 : 1;
}
