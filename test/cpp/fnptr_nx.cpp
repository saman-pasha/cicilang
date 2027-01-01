void g() {}
int main() {
  void (*p)() noexcept = g;
  return p ? 0 : 1;
}
