int h(void (*f)()) { return f ? 0 : 1; }
int main() {
  void *v = 0;
  return h(v);
}
