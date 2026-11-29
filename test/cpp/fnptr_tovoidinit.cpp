void g() {}
int main() {
  void *v = g;
  return v ? 0 : 1;
}
