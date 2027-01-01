int main() {
  typedef void (*F)();
  F f = 2;
  return f ? 0 : 1;
}
