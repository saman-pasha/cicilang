struct Y { int &r; };
int main() {
  Y a[2] = {};
  (void)a;
  return 0;
}
