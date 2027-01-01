int *g();
int main() {
  using IP = int *;
  IP p = g();
  double d = p;
  return (int)d;
}
