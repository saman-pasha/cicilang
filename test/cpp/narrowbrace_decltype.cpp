int main() {
  double d = 2.5;
  int v = 1;
  int x = decltype(v){d};
  return x;
}
