int main() {
  int a = 3;
  return reinterpret_cast<U *>(&a) != 0;
}
