// a block's designator that is no constant (1.6.196)
int main(void) {
  int w = 1;
  int v[3] = { [w] = 1 };
  return v[1]; }
