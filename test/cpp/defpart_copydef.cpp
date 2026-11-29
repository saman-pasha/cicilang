struct X { X(const X &) = default; };
int main() {
  X x;
  return 0;
}
