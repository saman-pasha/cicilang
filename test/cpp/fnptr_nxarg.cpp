void g() {}
int h(void (*f)() noexcept) { return f ? 0 : 1; }
int main() {
  return h(g);
}
