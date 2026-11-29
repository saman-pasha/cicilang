int main() {
  int a = 3;
  void *q = (U *) &a;
  return q != 0;
}
