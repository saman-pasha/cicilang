struct P { int v; operator int *() { return &v; } };
int main() {
  P p{1};
  return p(3);
}
