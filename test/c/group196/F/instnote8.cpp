template <class T> int f(T t) {
  int *p = t;
  return p != 0;
}
int g(int t) {
  int *p = t;
  return p != 0;
}
int h(char t) {
  int *p = t;
  return p != 0;
}
int main() { return f(1) + g(1) + f('a'); }
