namespace n { struct S { int v; int get() { return v; } }; }
int main() {
  const n::S s{};
  return s.get();
}
