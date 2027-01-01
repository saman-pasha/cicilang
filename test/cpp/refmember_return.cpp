struct Y { int &r; };
Y f() { return Y{}; }
int main() {
  (void)f;
  return 0;
}
