void g() {}
int main() {
  void (*q)() = g;
  void (*p)() noexcept = q;
  return p ? 0 : 1;
}
