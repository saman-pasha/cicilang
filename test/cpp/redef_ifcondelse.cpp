int f() { return 0; }
int main() {
  if (int x = f())
    return 1;
  else {
    int x = 2;
    return x;
  }
}
