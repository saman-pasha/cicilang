void g() {}
int main() {
  void (*p)() noexcept = nullptr;
  p = g;
  return p ? 0 : 1;
}
