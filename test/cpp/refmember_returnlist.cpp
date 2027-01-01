struct Y { int &r; };
Y f() { return {}; }
int main() {
  (void)f;
  return 0;
}
