struct Y { int &r; };
int main() {
  Y y = {};
  (void)y;
  return 0;
}
